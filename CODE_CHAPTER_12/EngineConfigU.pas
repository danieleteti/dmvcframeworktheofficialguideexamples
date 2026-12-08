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
  System.Rtti,
  Controllers.HomeU,
  Controllers.SecureU,
  AuthenticationU,
  RefreshTokenU,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  MVCFramework.Logger,
  MVCFramework.Cache,
  MVCFramework.JWT,
  MVCFramework.JWT.RSA,
  MVCFramework.Filters,
  MVCFramework.Filters.Authentication,
  MVCFramework.MinimalAPI,
  MVCFramework.DotEnv;

function BuildClaimsSetup: TJWTClaimsSetup;
begin
  Result := procedure(const JWT: TJWT)
    begin
      JWT.Claims.Issuer := dotEnv.Env('jwt.issuer', 'Ch12AuthDemo');
      JWT.Claims.ExpirationTime := Now + OneHour;
      JWT.Claims.NotBefore := Now - OneMinute * 5;
      JWT.Claims.IssuedAt := Now;
    end;
end;

function JWTSecret: string;
begin
  Result := dotEnv.Env('jwt.secret',
    'change-this-secret-in-production-use-a-strong-key');
end;

const
  CHECKED_CLAIMS: TJWTCheckableClaims =
    [TJWTCheckableClaim.ExpirationTime,
     TJWTCheckableClaim.NotBefore,
     TJWTCheckableClaim.IssuedAt];

procedure AddBlackList(var AOptions: TMVCJWTAuthenticationOptions);
begin
  AOptions.OnAcceptToken := procedure(AContext: TWebContext;
    AJWTToken: String; var AAccepted: Boolean)
    var
      lDummy: TValue;
    begin
      AAccepted := not TMVCCacheSingleton.Instance
        .Contains(AJWTToken, lDummy);
    end;
  AOptions.OnNewJWTToBlackList := procedure(AContext: TWebContext;
    AJWTToken: String)
    begin
      TMVCCacheSingleton.Instance.SetValue(AJWTToken, 1);
      LogI('Token revoked (blacklisted)');
    end;
end;

procedure AddJWTWithBlackList(AEngine: TMVCEngine);
var
  lOptions: TMVCJWTAuthenticationOptions;
begin
  lOptions := TMVCJWTAuthenticationOptions.Default;
  lOptions.Handler := TAppAuthentication.Create;
  lOptions.ClaimsSetup := BuildClaimsSetup();
  lOptions.Secret := JWTSecret;
  lOptions.ClaimsToCheck := CHECKED_CLAIMS;
  lOptions.AccessTokenParamName := dotEnv.Env('jwt.access_token_param', '');
  AddBlackList(lOptions);
  AEngine.Use(JWTAuthenticationBundle(lOptions));
end;

procedure AddBasicAuth(AEngine: TMVCEngine);
begin
  AEngine.Use(MemorySessionHTTPFilter(30,
    SessionCookieFlags(dotEnv.Env('session.cookie.secure', True))));
  AEngine.Use(BasicAuthenticationBundle(TAppAuthentication.Create,
    'Ch12 Realm'));
end;

procedure AddBasicAndJWT(AEngine: TMVCEngine);
begin
  AEngine.Use(MemorySessionHTTPFilter(30,
    SessionCookieFlags(dotEnv.Env('session.cookie.secure', True))));
  AEngine.Use(BasicAuthenticationBundle(TSchemeAuthentication.Create(True),
    'Ch12 Realm'));
  AEngine.Use(JWTAuthenticationBundle(TSchemeAuthentication.Create(False),
    BuildClaimsSetup(), JWTSecret, '/login'));
end;

procedure AddCustomAuth(AEngine: TMVCEngine);
begin
  AEngine.Use(MemorySessionHTTPFilter(30,
    SessionCookieFlags(dotEnv.Env('session.cookie.secure', True))));
  AEngine.Use(CustomAuthenticationBundle(TAppAuthentication.Create,
    '/auth/session'));
end;

procedure AddCSRFProtection(AEngine: TMVCEngine);
begin
  AEngine.Use(CSRFHTTPFilter(CSRFSecret, CSRFSessionId,
    'X-CSRF-Token', 'csrf_token', ['/login']));
end;

procedure AddJWTOverCookie(AEngine: TMVCEngine);
var
  lOptions: TMVCJWTCookieAuthenticationOptions;
begin
  lOptions := TMVCJWTCookieAuthenticationOptions.Default;
  lOptions.Handler := TAppAuthentication.Create;
  lOptions.ClaimsSetup := BuildClaimsSetup();
  lOptions.Secret := JWTSecret;
  lOptions.ClaimsToCheck := CHECKED_CLAIMS;
  lOptions.Cookie.Secure := dotEnv.Env('jwt.cookie.secure', True);
  lOptions.LoginAllowedOrigins := dotEnv.Env('login.allowed_origins', '')
    .Split([','], TStringSplitOptions.ExcludeEmpty);
  if Length(lOptions.LoginAllowedOrigins) = 0 then
    raise Exception.Create('login.allowed_origins is empty: ' +
      'list the origins of the pages that may log in');
  AEngine.Use(JWTCookieAuthenticationBundle(lOptions));
end;

procedure AddJWTAsymmetric(AEngine: TMVCEngine);
var
  lOptions: TMVCJWTAuthenticationOptions;
  lPrivateKeyFile: string;
  lPublicKeyFile: string;
begin
  lPrivateKeyFile := dotEnv.Env('JWT_PRIVATE_KEY_FILE',
    TPath.Combine(AppPath, 'jwt-private.pem'));
  lPublicKeyFile := dotEnv.Env('JWT_PUBLIC_KEY_FILE',
    TPath.Combine(AppPath, 'jwt-public.pem'));

  lOptions := TMVCJWTAuthenticationOptions.Default;
  lOptions.Handler := TAppAuthentication.Create;
  lOptions.ClaimsSetup := BuildClaimsSetup();
  lOptions.ClaimsToCheck := CHECKED_CLAIMS;
  lOptions.Signer := TRSAJWTSigner.CreateFromFiles(
    JWT_RS256, lPrivateKeyFile, lPublicKeyFile);
  AEngine.Use(JWTAuthenticationBundle(lOptions));
end;

procedure AddJWTRefresh(AEngine: TMVCEngine);
var
  lOptions: TMVCJWTAuthenticationOptions;
begin
  lOptions := TMVCJWTAuthenticationOptions.Default;
  lOptions.Handler := TAppAuthentication.Create;
  lOptions.Secret := JWTSecret;
  lOptions.RefreshToken.Issuer := dotEnv.Env('jwt.issuer', 'Ch12AuthDemo');
  lOptions.RefreshToken.AccessTokenTTLSeconds := 30;
  lOptions.RefreshToken.RefreshTokenTTLSeconds := 24 * 60 * 60;
  lOptions.LeewaySeconds := 5;
  lOptions.RefreshTokenStore := gRefreshStore;
  AddBlackList(lOptions);
  AEngine.Use(JWTAuthenticationBundle(lOptions));
end;

procedure AddReportRoutes(AEngine: TMVCEngine);
var
  lReports: TMVCRouteGroup<TObject>;
begin
  lReports := AEngine.Root.Prefix('/api/reports')
    .Use(RequireRoleEndpointFilter('admin'));
  lReports.MapGet<TWebContext>('/daily',
    function(Ctx: TWebContext): IMVCResponse
    begin
      Result := Ok(StrDict(['report', 'for'],
        ['daily', Ctx.LoggedUser.UserName]));
    end);
end;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lMode: string;
  lJWTMode: string;
begin
  AEngine.AddController(THomeController);
  AEngine.AddController(TSecureController);

  AEngine.Use(CORSHTTPFilter());
  AEngine.Use(CompressionHTTPFilter());

  lMode := dotEnv.Env('auth.mode', 'jwt').ToLower;
  LogI('Authentication mode: ' + lMode);

  if lMode = 'basic' then
    AddBasicAuth(AEngine)
  else if lMode = 'basic+jwt' then
    AddBasicAndJWT(AEngine)
  else if lMode = 'custom' then
    AddCustomAuth(AEngine)
  else if lMode = 'cookie' then
  begin
    AddCSRFProtection(AEngine);
    AddJWTOverCookie(AEngine);
  end
  else
  begin
    lJWTMode := dotEnv.Env('jwt.mode', 'symmetric').ToLower;
    LogI('JWT signing mode: ' + lJWTMode);
    if lJWTMode = 'asymmetric' then
      AddJWTAsymmetric(AEngine)
    else if lJWTMode = 'refresh' then
      AddJWTRefresh(AEngine)
    else
      AddJWTWithBlackList(AEngine);
  end;

  AddReportRoutes(AEngine);
end;

end.
