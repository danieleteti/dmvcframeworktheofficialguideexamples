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
  AuthenticationU,
  JsonRpcU,
  MVCFramework.JWT,
  MVCFramework.Middleware.JWT,
  System.DateUtils,
  MVCFramework.Commons,
  MVCFramework.Logger,
  MVCFramework.Middleware.CORS,
  MVCFramework.Middleware.Compression;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  LJWTClaimsSetup: TJWTClaimsSetup;
begin
  // Publish the plain object as a JSON-RPC endpoint. The delegate
  // builds a fresh instance per request; the framework owns and
  // frees it. The URL segment is the endpoint path.
  AEngine.PublishObject(
    function: TObject
    begin
      Result := THeroesRPC.Create;
    end, '/jsonrpc');

  LJWTClaimsSetup := procedure(const JWT: TJWT)
    begin
      JWT.Claims.Issuer := dotEnv.Env('JWT_ISSUER',
        'Ch16JsonRpcDemo');
      JWT.Claims.ExpirationTime := Now + OneHour;
      JWT.Claims.NotBefore := Now - OneMinute * 5;
      JWT.Claims.IssuedAt := Now;
    end;

  // JWT Bearer auth: POST username & password to /login to obtain a
  // token, then send it on JSON-RPC calls as a Bearer header.
  AEngine.AddMiddleware(
    UseJWTMiddleware(
      TAuthentication.Create,
      LJWTClaimsSetup,
      dotEnv.Env('JWT_SECRET',
        'change-this-secret-in-production-use-strong-key'),
      '/login',
      [TJWTCheckableClaim.ExpirationTime,
       TJWTCheckableClaim.NotBefore,
       TJWTCheckableClaim.IssuedAt],
      300
    )
  );
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
  AEngine.AddMiddleware(TMVCCORSMiddleware.Create);
end;

end.
