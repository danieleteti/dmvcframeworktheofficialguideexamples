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
  System.DateUtils,
  MVCFramework.Commons,
  MVCFramework.DotEnv,
  MVCFramework.Logger,
  MVCFramework.JWT,
  MVCFramework.Middleware.JWT,
  MVCFramework.Middleware.RateLimit,
  MVCFramework.Middleware.Trace,
  MVCFramework.ActiveRecord,
  MVCFramework.ActiveRecordController,
  MVCFramework.Middleware.ActiveRecord,
  MVCFramework.Middleware.Compression,
  Controllers.HomeU,
  Controllers.BooksU,
  Controllers.LendingsU,
  Controllers.AuthU,
  AuthHandlerU,
  BlackListU,
  ConnectionU,
  EntitiesU;

// The claims carried by every token. The username and roles claims
// are added by the middleware itself; here we only set the standard
// registered claims (issuer, lifetime, validity window).
procedure SetupClaims(const JWT: TJWT);
begin
  JWT.Claims.Issuer := 'Municipal Library Auth';
  JWT.Claims.ExpirationTime := Now + OneHour;
  JWT.Claims.NotBefore := Now - OneMinute * 5;
  JWT.Claims.IssuedAt := Now;
end;

procedure AddLoginRateLimit(AEngine: TMVCEngine);
var
  lRateLimit: TMVCRateLimitMiddleware;
begin
  // Blunt brute-force attempts on the login endpoint: at most a few
  // attempts per client IP inside a short window. The browse and
  // write API is excluded, so only /login (and /logout) is throttled.
  lRateLimit := TMVCRateLimitMiddleware.Create(
    dotEnv.Env('login.rate.limit', 5),
    dotEnv.Env('login.rate.window_seconds', 60),
    rlkIPAddress);
  lRateLimit.AddExcludedPath('/api');
  AEngine.AddMiddleware(lRateLimit);
end;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lSecret: string;
  lUseCookie: Boolean;
begin
  // Hand-written CRUD controllers (functional actions).
  AEngine.AddController(THomeController);
  AEngine.AddController(TBooksController);
  AEngine.AddController(TLendingsController);
  AEngine.AddController(TAuthController);

  // "CRUD for free": authors are exposed through the built-in
  // TMVCActiveRecordController.
  ActiveRecordMappingRegistry.AddEntity('authors', TAuthor);
  AEngine.AddController(TMVCActiveRecordController, '/api/entities');

  // Request tracing: one log line per request, for the audit trail.
  AEngine.AddMiddleware(TMVCTraceMiddleware.Create);

  // Login rate limiting (ties to Chapter 14).
  AddLoginRateLimit(AEngine);

  lSecret := dotEnv.Env('jwt.secret', 'change-me-in-production');
  lUseCookie := dotEnv.Env('jwt.use_cookie', False);

  if lUseCookie then
  begin
    // Browser variant: the token travels in an HTTPOnly cookie that
    // JavaScript cannot read. SetCookieSecure(False) is only for local
    // HTTP development; in production the cookie must be Secure (see
    // Chapter 23 for HTTPS).
    LogI('JWT mode: HTTPOnly cookie');
    AEngine.AddMiddleware(
      UseJWTCookieAuthentication(
        TLibraryAuthHandler.Create,
        SetupClaims,
        lSecret,
        '/login',
        '/logout',
        [TJWTCheckableClaim.ExpirationTime,
         TJWTCheckableClaim.NotBefore])
      .SetCookieSecure(False));
  end
  else
  begin
    // Default variant: the token travels in the Authorization Bearer
    // header. Best for non-browser clients (curl, Bruno, services).
    LogI('JWT mode: Authorization Bearer header');
    AEngine.AddMiddleware(
      UseJWTMiddleware(
        TLibraryAuthHandler.Create,
        SetupClaims,
        lSecret,
        '/login',
        [TJWTCheckableClaim.ExpirationTime,
         TJWTCheckableClaim.NotBefore]));

    // Revocation: /logout blacklists the presented token, and every
    // later request carrying a blacklisted token is rejected.
    AEngine.AddMiddleware(
      UseJWTBlackListMiddleware(AcceptToken, RevokeToken, '/logout'));
  end;

  // The REQUIRED ActiveRecord middleware: it opens (and releases) the
  // connection around every request.
  AEngine.AddMiddleware(
    TMVCActiveRecordMiddleware.Create(CON_DEF_NAME, ''));

  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
end;

end.
