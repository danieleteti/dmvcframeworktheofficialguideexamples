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
  JWT_SECRET = 'chapter-27-demo-secret-please-change-in-production';

implementation

uses
  System.SysUtils,
  System.DateUtils,
  MVCFramework.Commons,
  MVCFramework.JWT,
  MVCFramework.Filters.Authentication,
  SampleControllerU,
  SampleUploadControllerU,
  SampleSSEControllerU,
  SampleAuthU;

procedure ConfigureSampleEngine(AEngine: TMVCEngine);
var
  LJWTOptions: TMVCJWTAuthenticationOptions;
begin
  AEngine.AddController(TSampleController);
  AEngine.AddController(TSampleUploadController);
  AEngine.AddController(TTicksSSEController);

  LJWTOptions := TMVCJWTAuthenticationOptions.Default;
  LJWTOptions.Handler := TSampleAuth.Create;
  LJWTOptions.ClaimsSetup := procedure(const JWT: TJWT)
    begin
      JWT.Claims.Issuer := 'Chapter27';
      JWT.Claims.ExpirationTime := Now + OneHour;
      JWT.Claims.NotBefore := Now - OneMinute * 5;
      JWT.Claims.IssuedAt := Now;
    end;
  LJWTOptions.Secret := JWT_SECRET;
  LJWTOptions.LoginURL := '/login';
  LJWTOptions.ClaimsToCheck := [TJWTCheckableClaim.ExpirationTime,
    TJWTCheckableClaim.NotBefore, TJWTCheckableClaim.IssuedAt];
  LJWTOptions.LeewaySeconds := 300;
  AEngine.Use(JWTAuthenticationBundle(LJWTOptions));
end;

end.
