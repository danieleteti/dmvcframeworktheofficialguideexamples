// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit EngineConfigU;

interface

uses
  MVCFramework;

procedure ConfigureEngine(AEngine: TMVCEngine);

implementation

uses
  System.SysUtils,
  System.IOUtils,
  System.DateUtils,
  MVCFramework.Commons,
  MVCFramework.DotEnv,
  MVCFramework.Logger,
  MVCFramework.JWT,
  MVCFramework.Filters,
  MVCFramework.Filters.Authentication,
  MVCFramework.Filters.ActiveRecord,
  MVCFramework.Filters.APIGuard,
  MVCFramework.ActiveRecord,
  MVCFramework.ActiveRecordController,
  Controllers.HomeU,
  Controllers.BooksU,
  Controllers.LendingsU,
  Controllers.AuthU,
  AuthHandlerU,
  BlackListU,
  ConnectionU,
  EntitiesU;

procedure SetupClaims(const JWT: TJWT);
begin
  JWT.Claims.Issuer := 'Municipal Library Auth';
  JWT.Claims.ExpirationTime := Now + OneHour;
  JWT.Claims.NotBefore := Now - OneMinute * 5;
  JWT.Claims.IssuedAt := Now;
end;

var
  gGuard: IMVCAPIGuard;
  gRateLimitStorage: IMVCRateLimitStorage;

procedure AddAPIGuard(AEngine: TMVCEngine);
begin
  gGuard.UseClientIp := MVCTrustProxyForwardedHeaders;
  AEngine.Use(APIGuardHTTPFilter(gGuard));
end;

procedure AddLoginRateLimit(AEngine: TMVCEngine);
var
  lOptions: TMVCRateLimitOptions;
begin
  lOptions := TMVCRateLimitOptions.Default;
  lOptions.MaxRequests := dotEnv.Env('login.rate.limit', 5);
  lOptions.WindowSeconds := dotEnv.Env('login.rate.window_seconds', 60);
  lOptions.KeyType := rlkIPAddress;
  lOptions.ExcludedPaths := ['/api'];
  lOptions.Storage := gRateLimitStorage;
  lOptions.OnExceeded :=
    procedure(const AContext: TWebContext; const AKey: string;
      const ALimit, AWindowSeconds: Integer)
    begin
      LogW(Format('AUTH rate limit exceeded for %s (%d requests per %d s)',
        [AKey, ALimit, AWindowSeconds]));
    end;
  AEngine.Use(RateLimitHTTPFilter(lOptions));
end;

procedure AddJWTBearer(AEngine: TMVCEngine; const ASecret: string);
var
  lOptions: TMVCJWTAuthenticationOptions;
begin
  lOptions := TMVCJWTAuthenticationOptions.Default;
  lOptions.Handler := TLibraryAuthHandler.Create;
  lOptions.ClaimsSetup := SetupClaims;
  lOptions.Secret := ASecret;
  lOptions.ClaimsToCheck := [TJWTCheckableClaim.ExpirationTime,
    TJWTCheckableClaim.NotBefore];
  lOptions.OnAcceptToken := AcceptToken;
  lOptions.OnNewJWTToBlackList := RevokeToken;
  AEngine.Use(JWTAuthenticationBundle(lOptions));
end;

procedure AddJWTCookie(AEngine: TMVCEngine; const ASecret: string);
var
  lOptions: TMVCJWTCookieAuthenticationOptions;
begin
  lOptions := TMVCJWTCookieAuthenticationOptions.Default;
  lOptions.Handler := TLibraryAuthHandler.Create;
  lOptions.ClaimsSetup := SetupClaims;
  lOptions.Secret := ASecret;
  lOptions.ClaimsToCheck := [TJWTCheckableClaim.ExpirationTime,
    TJWTCheckableClaim.NotBefore];
  lOptions.Cookie.Secure := dotEnv.Env('jwt.cookie.secure', True);
  lOptions.LoginAllowedOrigins := dotEnv.Env('login.allowed_origins', '')
    .Split([','], TStringSplitOptions.ExcludeEmpty);
  if Length(lOptions.LoginAllowedOrigins) = 0 then
    raise Exception.Create('login.allowed_origins is empty: ' +
      'list the origins of the library front end');
  AEngine.Use(JWTCookieAuthenticationBundle(lOptions));
end;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lSecret: string;
begin
  AEngine.AddController(THomeController);
  AEngine.AddController(TBooksController);
  AEngine.AddController(TLendingsController);
  AEngine.AddController(TAuthController);

  ActiveRecordMappingRegistry.AddEntity('authors', TAuthor);
  AEngine.AddController(TMVCActiveRecordController, '/api/entities');

  AddAPIGuard(AEngine);

  AEngine.Use(TraceHTTPFilter());

  AddLoginRateLimit(AEngine);

  AEngine.Use(SecurityHeadersHTTPFilter());
  AEngine.Use(CompressionHTTPFilter());

  AEngine.Use(ActiveRecordHTTPFilter(CON_DEF_NAME, ''));

  lSecret := dotEnv.Env('jwt.secret', 'change-me-in-production');
  if dotEnv.Env('jwt.use_cookie', False) then
  begin
    LogI('JWT mode: HTTPOnly cookie');
    AddJWTCookie(AEngine, lSecret);
  end
  else
  begin
    LogI('JWT mode: Authorization Bearer header');
    AddJWTBearer(AEngine, lSecret);
  end;
end;

initialization

gGuard := TMVCAPIGuard.Create(
  TMVCAPIGuardFileStorage.Create(TPath.Combine(AppPath, 'blacklist.txt')));
gGuard.AuditLog := TMVCAPIGuardFileAuditLog.Create(
  TPath.Combine(AppPath, 'apiguard_audit.txt'));
gGuard.BruteForce.Configure(10, 300, 3600).OnPaths(['/login']);
gRateLimitStorage := TMVCInMemoryRateLimitStorage.Create;

finalization

gGuard := nil;
gRateLimitStorage := nil;

end.
