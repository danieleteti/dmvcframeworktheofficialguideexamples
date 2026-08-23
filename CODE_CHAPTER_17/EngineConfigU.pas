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
  MVCFramework.Middleware.JWT,
  MVCFramework.Middleware.CORS,
  MVCFramework.Middleware.Compression,
  MVCFramework.Middleware.StaticFiles,
  MVCFramework.Middleware.Swagger,
  MVCFramework.Swagger.Commons,
  Controllers.HomeU,
  Controllers.BooksU,
  AuthenticationU;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  LJWTClaimsSetup: TJWTClaimsSetup;
  LSwaggerInfo: TMVCSwaggerInfo;
begin
  // Controllers
  AEngine.AddController(THomeController);
  AEngine.AddController(TBooksController);
  // Controllers - END

  LJWTClaimsSetup := procedure(const JWT: TJWT)
    begin
      JWT.Claims.Issuer := dotEnv.Env('JWT_ISSUER',
        'Ch17SwaggerDemo');
      JWT.Claims.ExpirationTime := Now + OneHour;
      JWT.Claims.NotBefore := Now - OneMinute * 5;
      JWT.Claims.IssuedAt := Now;
    end;

  // The Swagger info block describes the API as a whole.
  LSwaggerInfo.Title := 'Municipal Library API';
  LSwaggerInfo.Version := 'v1';
  LSwaggerInfo.Description :=
    'A small library API documented with OpenAPI, served ' +
    'by DMVCFramework ' + DMVCFRAMEWORK_VERSION + '.';
  LSwaggerInfo.ContactName := 'Daniele Teti';
  LSwaggerInfo.ContactEmail := 'd.teti@bittime.it';
  LSwaggerInfo.ContactUrl := 'https://www.danieleteti.it';
  LSwaggerInfo.LicenseName := 'Apache 2.0';
  LSwaggerInfo.LicenseUrl :=
    'https://www.apache.org/licenses/LICENSE-2.0';

  // Middleware
  // JWT Bearer auth (Authorization header, for API clients).
  // The Swagger middleware detects it and adds a bearer
  // security definition so the UI can send the token.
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

  // Serve the Swagger UI assets under /swagger.
  AEngine.AddMiddleware(TMVCStaticFilesMiddleware.Create(
    '/swagger',
    TPath.Combine(AppPath, 'www'),
    'index.html'));

  // Generate and serve the OpenAPI document at /swagger.json.
  // The host is set explicitly so the "Try it out" calls target
  // the right address (the request Host already carries the port).
  AEngine.AddMiddleware(TMVCSwaggerMiddleware.Create(
    AEngine,
    LSwaggerInfo,
    '/swagger.json',
    JWT_DEFAULT_DESCRIPTION,
    False,
    'localhost:' + dotEnv.Env('dmvc.server.port', '8105'),
    '',
    '',
    [psHTTP, psHTTPS],
    True));

  AEngine.AddMiddleware(TMVCCORSMiddleware.Create);
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
  // Middleware - END
end;

end.
