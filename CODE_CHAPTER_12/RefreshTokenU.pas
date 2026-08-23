// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit RefreshTokenU;

// Access + refresh token wiring (jwt.mode=refresh). The access token is a
// short-lived JWT validated by the usual TMVCJWTAuthenticationMiddleware; the
// refresh token is an opaque, revocable string rotated on every use. The
// refresh endpoint itself (POST /auth/refresh) is owned by the refresh
// middleware, so the only thing left to a controller is the login action,
// which must return BOTH tokens.

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  JsonDataObjects,
  MVCFramework.JWT.RefreshToken;

type
  // POST /login -> { access_token, refresh_token, token_type, expires_in }.
  // Public (TAppAuthentication.OnRequest only protects TSecureController).
  [MVCPath('/login')]
  TRefreshLoginController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    function Login: TJSONObject;
  end;

// Process-wide refresh config/store/core, shared by the login action and the
// refresh middleware. They MUST agree on secret + HMAC algorithm + issuer with
// the JWT validation middleware, or the access tokens will not verify.
var
  gRefreshCfg: TMVCRefreshTokenConfig;
  gRefreshStore: IMVCRefreshTokenStore;
  gRefreshCore: IMVCRefreshTokenCore;

procedure InitRefreshTokens(const ASecret, AIssuer: string);

implementation

uses
  System.SysUtils,
  MVCFramework.Logger,
  UsersU;

procedure InitRefreshTokens(const ASecret, AIssuer: string);
begin
  gRefreshCfg := TMVCRefreshTokenConfig.Default(ASecret);
  gRefreshCfg.Issuer := AIssuer;
  // Short access token makes the refresh observable in a demo; a real API
  // would use minutes for access and days for refresh.
  gRefreshCfg.AccessTokenTTLSeconds := 30;
  gRefreshCfg.RefreshTokenTTLSeconds := 24 * 60 * 60; // 1 day
  // In-memory store: simple, but not durable across restarts. Production uses
  // TMVCActiveRecordRefreshTokenStore (MVCFramework.JWT.RefreshToken.ActiveRecord).
  gRefreshStore := TMVCInMemoryRefreshTokenStore.Create;
  gRefreshCore := TMVCRefreshTokenCore.Create(gRefreshCfg, gRefreshStore);
end;

{ TRefreshLoginController }

function TRefreshLoginController.Login: TJSONObject;
var
  lBody: TJSONObject;
  lUser, lPass: string;
  lRoles: TArray<string>;
  lAccess, lRefresh: string;
begin
  lBody := StrToJSONObject(Context.Request.Body);
  try
    lUser := lBody.S['username'];
    lPass := lBody.S['password'];
  finally
    lBody.Free;
  end;

  // Same PBKDF2-backed user store the rest of the chapter uses.
  if not Users.TryAuthenticate(lUser, lPass, lRoles) then
    raise EMVCException.Create(HTTP_STATUS.Unauthorized, 'Invalid credentials');

  // Mint the pair: the access token carries username + roles; the refresh
  // token is stored (hashed) so it can be rotated and revoked.
  gRefreshCore.NewTokenPair(lUser, string.Join(',', lRoles), lAccess, lRefresh);
  LogI('Issued token pair for ' + lUser);

  Result := TJSONObject.Create;
  Result.S['access_token'] := lAccess;
  Result.S['refresh_token'] := lRefresh;
  Result.S['token_type'] := 'bearer';
  Result.I['expires_in'] := gRefreshCfg.AccessTokenTTLSeconds;
end;

end.
