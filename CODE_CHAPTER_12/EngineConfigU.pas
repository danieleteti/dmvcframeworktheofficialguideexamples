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
  MVCFramework.Logger,
  MVCFramework.Cache,
  MVCFramework.HMAC,
  MVCFramework.JWT,
  MVCFramework.JWT.RSA,
  MVCFramework.JWT.RefreshToken,
  MVCFramework.Middleware.JWT,
  MVCFramework.Middleware.Authentication,
  MVCFramework.Middleware.Session,
  MVCFramework.Middleware.CORS,
  MVCFramework.Middleware.Compression;

// Shared claims setup: issuer, validity window, issue time.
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

// --- Mode 1 (default): JWT bearer + token blacklist -------------------
procedure AddJWTWithBlackList(AEngine: TMVCEngine);
var
  lClaims: TJWTClaimsSetup;
  lOnAcceptToken: TMVCOnAcceptTokenProc;
  lOnRevokeToken: TMVCOnNewJWTToBlackList;
begin
  lClaims := BuildClaimsSetup();
  // A token is accepted only if it is NOT in the blacklist cache.
  lOnAcceptToken := procedure(AContext: TWebContext;
    AJWTToken: String; var AAccepted: Boolean)
    var
      lDummy: TValue;
    begin
      AAccepted := not TMVCCacheSingleton.Instance
        .Contains(AJWTToken, lDummy);
    end;

  // Logout drops the current token into the blacklist cache.
  lOnRevokeToken := procedure(AContext: TWebContext;
    AJWTToken: String)
    begin
      TMVCCacheSingleton.Instance.SetValue(AJWTToken, 1);
      LogI('Token revoked (blacklisted)');
    end;

  AEngine.AddMiddleware(
    UseJWTMiddleware(
      TAppAuthentication.Create,
      lClaims,
      JWTSecret,
      '/login',
      CHECKED_CLAIMS,
      300));

  AEngine.AddMiddleware(
    UseJWTBlackListMiddleware(
      lOnAcceptToken,
      lOnRevokeToken,
      '/logout'));
end;

// --- Mode 2: HTTP Basic authentication --------------------------------
procedure AddBasicAuth(AEngine: TMVCEngine);
begin
  // Basic auth keeps the identity in a server session, so a session
  // middleware must come first in the pipeline.
  AEngine.AddMiddleware(UseMemorySessionMiddleware(30));
  AEngine.AddMiddleware(
    TMVCBasicAuthenticationMiddleware.Create(
      TAppAuthentication.Create,
      'Ch11 Realm'));
end;

// --- Mode 3: JWT carried in an HTTPOnly cookie ------------------------
procedure AddJWTOverCookie(AEngine: TMVCEngine);
var
  lClaims: TJWTClaimsSetup;
begin
  lClaims := BuildClaimsSetup();
  // Same JWT validation, but the token rides in a Set-Cookie/Cookie
  // pair instead of the Authorization header. /logout clears it.
  // The cookie flags are defaults of this middleware and are spelled out
  // here so the security posture is readable at the call site.
  AEngine.AddMiddleware(
    UseJWTCookieAuthentication(
      TAppAuthentication.Create,
      lClaims,
      JWTSecret,
      '/login',
      '/logout',
      CHECKED_CLAIMS,
      300)
    .SetCookieSecure(True)
    .SetCookieSameSite(ssStrict));
end;

// --- Mode 4: JWT signed with RS256 (asymmetric keypair) ---------------
procedure AddJWTAsymmetric(AEngine: TMVCEngine);
var
  lClaims: TJWTClaimsSetup;
  lPrivateKeyFile: string;
  lPublicKeyFile: string;
begin
  lClaims := BuildClaimsSetup();
  // The PEM keypair lives next to the executable. The paths can be
  // overridden with the JWT_PRIVATE_KEY_FILE / JWT_PUBLIC_KEY_FILE keys.
  lPrivateKeyFile := dotEnv.Env('JWT_PRIVATE_KEY_FILE',
    TPath.Combine(AppPath, 'jwt-private.pem'));
  lPublicKeyFile := dotEnv.Env('JWT_PUBLIC_KEY_FILE',
    TPath.Combine(AppPath, 'jwt-public.pem'));

  // Same auth handler and claims, but the token is signed with the
  // private RSA key and verified with the public one (RS256). The
  // signer overload of UseJWTMiddleware takes an IJWTSigner instead
  // of a shared secret string.
  AEngine.AddMiddleware(
    UseJWTMiddleware(
      TAppAuthentication.Create,
      lClaims,
      TRSAJWTSigner.CreateFromFiles(
        JWT_RS256, lPrivateKeyFile, lPublicKeyFile),
      '/login',
      CHECKED_CLAIMS,
      300));
end;

// --- Mode 5: short access token + revocable refresh token -------------
procedure AddJWTRefresh(AEngine: TMVCEngine);
begin
  // Build the shared config/store/core. The JWT validation middleware below
  // must agree on secret, HMAC algorithm (HS512) and issuer.
  InitRefreshTokens(JWTSecret, dotEnv.Env('jwt.issuer', 'Ch12AuthDemo'));

  // The login action returns both tokens, so the JWT middleware auto-login is
  // not used: point it at an unused segment and let /login reach the
  // controller. We only check ExpirationTime — the access token is meant to
  // expire fast and be refreshed, not blacklisted.
  AEngine.AddController(TRefreshLoginController);
  AEngine.AddMiddleware(
    UseJWTMiddleware(
      TAppAuthentication.Create,
      procedure(const JWT: TJWT)
      begin
        JWT.Claims.Issuer := gRefreshCfg.Issuer;
      end,
      JWTSecret,
      '/__jwt_autologin_unused',
      [TJWTCheckableClaim.ExpirationTime],
      0,
      HMAC_HS512));

  // Owns POST /auth/refresh: validates + rotates the refresh token, detects
  // reuse (replay revokes the whole family) and renders a fresh pair.
  AEngine.AddMiddleware(
    TMVCJWTRefreshTokenMiddleware.Create(gRefreshCfg, gRefreshStore));
end;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lMode: string;
  lJWTMode: string;
begin
  // Controllers
  AEngine.AddController(THomeController);
  AEngine.AddController(TSecureController);

  // Pick the authentication style at startup via dotEnv.
  // Default is the JWT bearer + blacklist path (the verified flow).
  lMode := dotEnv.Env('auth.mode', 'jwt').ToLower;
  LogI('Authentication mode: ' + lMode);

  if lMode = 'basic' then
    AddBasicAuth(AEngine)
  else if lMode = 'cookie' then
    AddJWTOverCookie(AEngine)
  else
  begin
    // Within the bearer path, jwt.mode selects how the token is
    // signed: 'symmetric' (default, HMAC-HS512 + blacklist) or
    // 'asymmetric' (RS256 with a PEM keypair). The default keeps the
    // original behavior untouched.
    lJWTMode := dotEnv.Env('jwt.mode', 'symmetric').ToLower;
    LogI('JWT signing mode: ' + lJWTMode);
    if lJWTMode = 'asymmetric' then
      AddJWTAsymmetric(AEngine)
    else if lJWTMode = 'refresh' then
      AddJWTRefresh(AEngine)
    else
      AddJWTWithBlackList(AEngine);
  end;

  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
  AEngine.AddMiddleware(TMVCCORSMiddleware.Create);
end;

end.
