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
  MVCFramework.Filters,
  MVCFramework.Filters.Authentication,
  System.DateUtils,
  MVCFramework.Commons,
  MVCFramework.Logger,
  MVCFramework.JSONRPC;

procedure HeroesExceptionHandler(E: Exception; Context: TWebContext;
  var ErrorInfo: TMVCJSONRPCExceptionErrorInfo;
  var ExceptionHandled: Boolean);
begin
  if E is EHeroNotFound then
  begin
    ErrorInfo.Code := JSONRPC_USER_ERROR + 2;
    ErrorInfo.Msg := E.Message;
    ExceptionHandled := True;
  end;
end;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lJWTOptions: TMVCJWTAuthenticationOptions;
begin
  AEngine.PublishObject(
    function: TObject
    begin
      Result := THeroesRPC.Create;
    end, '/jsonrpc', HeroesExceptionHandler);

  AEngine.Use(CompressionHTTPFilter());

  lJWTOptions := TMVCJWTAuthenticationOptions.Default;
  lJWTOptions.Handler := TAuthentication.Create;
  lJWTOptions.ClaimsSetup := procedure(const JWT: TJWT)
    begin
      JWT.Claims.Issuer := dotEnv.Env('JWT_ISSUER',
        'Ch16JsonRpcDemo');
      JWT.Claims.ExpirationTime := Now + OneHour;
      JWT.Claims.NotBefore := Now - OneMinute * 5;
      JWT.Claims.IssuedAt := Now;
    end;
  lJWTOptions.Secret := dotEnv.Env('JWT_SECRET',
    'change-this-secret-in-production-use-strong-key');
  lJWTOptions.ClaimsToCheck := [TJWTCheckableClaim.ExpirationTime,
    TJWTCheckableClaim.NotBefore, TJWTCheckableClaim.IssuedAt];
  AEngine.Use(JWTAuthenticationBundle(lJWTOptions));
end;

end.
