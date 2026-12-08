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
  System.IOUtils,
  System.DateUtils,
  System.SysUtils,
  MVCFramework.Commons,
  MVCFramework.Logger,
  MVCFramework.JWT,
  MVCFramework.Filters,
  MVCFramework.Filters.Authentication,
  MVCFramework.Filters.Swagger,
  MVCFramework.Filters.OpenAPI,
  MVCFramework.Swagger.Commons,
  MVCFramework.OpenAPI3,
  JsonDataObjects,
  Controllers.HomeU,
  Controllers.BooksU,
  AuthenticationU;

type
  TLoginOpenAPISource = class(TInterfacedObject, IMVCOpenAPISource)
  public
    procedure CollectOperations(const APathsObject: TJsonObject;
      const ASchemaBuilder: TMVCOpenAPISchemaBuilder);
  end;

procedure TLoginOpenAPISource.CollectOperations(
  const APathsObject: TJsonObject;
  const ASchemaBuilder: TMVCOpenAPISchemaBuilder);
var
  lOperation, lParam: TJsonObject;
  lName: string;
begin
  lOperation := APathsObject.O['/login'].O['post'];
  lOperation.A['tags'].Add('JWT Authentication');
  lOperation.S['summary'] := 'Log in and get a JWT';
  lOperation.S['operationId'] := 'login';
  for lName in ['jwtusername', 'jwtpassword'] do
  begin
    lParam := lOperation.A['parameters'].AddObject;
    lParam.S['name'] := lName;
    lParam.S['in'] := 'header';
    lParam.B['required'] := True;
    lParam.O['schema'].S['type'] := 'string';
  end;
  lOperation.O['responses'].O['200'].S['description'] :=
    'The token, as {"token": "..."}';
  lOperation.O['responses'].O['401'].S['description'] :=
    'Wrong credentials';
end;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lJWTOptions: TMVCJWTAuthenticationOptions;
  lSwaggerInfo: TMVCSwaggerInfo;
  lOpenAPIInfo: TMVCOpenAPIInfo;
  lSwaggerUIOptions: TMVCStaticFilesOptions;
begin
  AEngine.AddController(THomeController);
  AEngine.AddController(TBooksController);

  lSwaggerInfo.Title := 'Municipal Library API';
  lSwaggerInfo.Version := 'v1';
  lSwaggerInfo.Description :=
    'A small library API documented with OpenAPI, served ' +
    'by DMVCFramework ' + DMVCFRAMEWORK_VERSION + '.';
  lSwaggerInfo.ContactName := 'Daniele Teti';
  lSwaggerInfo.ContactEmail := 'd.teti@bittime.it';
  lSwaggerInfo.ContactUrl := 'https://www.danieleteti.it';
  lSwaggerInfo.LicenseName := 'Apache 2.0';
  lSwaggerInfo.LicenseUrl :=
    'https://www.apache.org/licenses/LICENSE-2.0';

  AEngine.Use(CORSHTTPFilter('*'));
  AEngine.Use(CompressionHTTPFilter());

  lSwaggerUIOptions := TMVCStaticFilesOptions.Default;
  lSwaggerUIOptions.Prefix := '/swagger';
  lSwaggerUIOptions.RootFolder := TPath.Combine(AppPath, 'www');
  AEngine.Use(StaticFilesHTTPFilter(lSwaggerUIOptions));

  AEngine.Use(SwaggerHTTPFilter(
    AEngine,
    lSwaggerInfo,
    '/swagger.json',
    JWT_DEFAULT_DESCRIPTION,
    [],
    '',
    '',
    '',
    [psHTTP, psHTTPS]));

  AEngine.Use(SwaggerHTTPFilter(
    AEngine,
    lSwaggerInfo,
    '/openapi.json',
    JWT_DEFAULT_DESCRIPTION,
    [],
    '',
    '',
    '',
    [psHTTP, psHTTPS],
    ssvOpenAPI3));

  lOpenAPIInfo.Title := lSwaggerInfo.Title;
  lOpenAPIInfo.Version := lSwaggerInfo.Version;
  lOpenAPIInfo.Description := lSwaggerInfo.Description;
  AEngine.Use(OpenAPIHTTPFilter(AEngine, lOpenAPIInfo,
    [TLoginOpenAPISource.Create], '/openapi31.json'));

  lJWTOptions := TMVCJWTAuthenticationOptions.Default;
  lJWTOptions.Handler := TAuthentication.Create;
  lJWTOptions.ClaimsSetup := procedure(const JWT: TJWT)
    begin
      JWT.Claims.Issuer := dotEnv.Env('JWT_ISSUER',
        'Ch17SwaggerDemo');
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
