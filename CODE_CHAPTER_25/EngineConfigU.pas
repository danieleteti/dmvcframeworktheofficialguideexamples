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
  Controllers.HomeU,
  Controllers.HealthU,
  Controllers.PeopleU,
  MVCFramework.Commons,
  MVCFramework.Filters,
  MVCFramework.Filters.APIGuard;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lGuard: IMVCAPIGuard;
begin
  AEngine.AddController(THomeController);
  AEngine.AddController(THealthController);
  AEngine.AddController(TPeopleController);

  lGuard := TMVCAPIGuard.Create;
  lGuard.UseClientIp := MVCTrustProxyForwardedHeaders;

  AEngine
    .Use(APIGuardHTTPFilter(lGuard))
    .Use(CompressionHTTPFilter())
    .Use(CORSHTTPFilter());
end;

end.
