// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit SampleEngineConfigU;

interface

uses
  MVCFramework;

procedure ConfigureSampleEngine(AEngine: TMVCEngine);

const
  // Demo secret. In production read it from the environment.
  JWT_SECRET = 'chapter-25-demo-secret-please-change-in-production';

implementation

uses
  System.SysUtils,
  System.DateUtils,
  MVCFramework.Commons,
  MVCFramework.JWT,
  MVCFramework.Middleware.JWT,
  SampleControllerU,
  SampleUploadControllerU,
  SampleSSEControllerU,
  SampleAuthU;

procedure ConfigureSampleEngine(AEngine: TMVCEngine);
var
  LClaimsSetup: TJWTClaimsSetup;
begin
  AEngine.AddController(TSampleController);
  AEngine.AddController(TSampleUploadController);
  AEngine.AddController(TTicksSSEController);

  LClaimsSetup := procedure(const JWT: TJWT)
    begin
      JWT.Claims.Issuer := 'Chapter25';
      JWT.Claims.ExpirationTime := Now + OneHour;
      JWT.Claims.NotBefore := Now - OneMinute * 5;
      JWT.Claims.IssuedAt := Now;
    end;

  // Bearer JWT auth. POST username and password to /login to get a token.
  AEngine.AddMiddleware(
    UseJWTMiddleware(
      TSampleAuth.Create,
      LClaimsSetup,
      JWT_SECRET,
      '/login',
      [TJWTCheckableClaim.ExpirationTime,
       TJWTCheckableClaim.NotBefore,
       TJWTCheckableClaim.IssuedAt],
      300));
end;

end.
