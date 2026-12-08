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
  Controllers.BooksU,
  System.SysUtils,
  System.IOUtils,
  Controllers.HomeU,
  AuthenticationU,
  System.DateUtils,
  MVCFramework.JWT,
  MVCFramework.Filters.Authentication,
  MVCFramework.Swagger.Commons,
  MVCFramework.Filters.Swagger,
  MVCFramework.Filters,
  MVCFramework.Commons,
  MVCFramework.Logger;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lJWTOptions: TMVCJWTAuthenticationOptions;
  lSwaggerInfo: TMVCSwaggerInfo;
  lSwaggerUIOptions: TMVCStaticFilesOptions;
begin
  AEngine.AddController(THomeController);
  AEngine.AddController(TBooksController);

  AEngine.Use(CORSHTTPFilter('*'));
  AEngine.Use(CompressionHTTPFilter(1024));
  if dotEnv.Env('dmvc.openapi.enabled', False) then
  begin
    lSwaggerInfo.Title := 'GettingStarted';
    lSwaggerInfo.Version := 'v1';
    lSwaggerInfo.Description := 'GettingStarted API';
    AEngine.Use(SwaggerHTTPFilter(AEngine, lSwaggerInfo, '/openapi.json',
      JWT_DEFAULT_DESCRIPTION, [sauBearer], '', '', '', [psHTTP], ssvOpenAPI3));
    lSwaggerUIOptions := TMVCStaticFilesOptions.Default;
    lSwaggerUIOptions.Prefix := '/swagger';
    lSwaggerUIOptions.RootFolder := TPath.Combine(TPath.Combine(AppPath, 'www'), 'swagger');
    AEngine.Use(StaticFilesHTTPFilter(lSwaggerUIOptions));
  end;

  lJWTOptions := TMVCJWTAuthenticationOptions.Default;
  lJWTOptions.Handler := TAuthentication.Create;
  lJWTOptions.ClaimsSetup := procedure(const JWT: TJWT)
    begin
      JWT.Claims.Issuer := dotEnv.Env('JWT_ISSUER', 'GettingStarted');
      JWT.Claims.ExpirationTime := Now + OneHour;
      JWT.Claims.NotBefore := Now - OneMinute * 5;
      JWT.Claims.IssuedAt := Now;
    end;
  lJWTOptions.Secret := dotEnv.Env('JWT_SECRET');
  lJWTOptions.ClaimsToCheck := [TJWTCheckableClaim.ExpirationTime, TJWTCheckableClaim.NotBefore, TJWTCheckableClaim.IssuedAt];
  AEngine.Use(JWTAuthenticationBundle(lJWTOptions));
end;

end.
