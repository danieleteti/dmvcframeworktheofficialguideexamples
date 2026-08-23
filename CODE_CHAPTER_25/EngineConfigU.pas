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

// Engine configuration shared by every deployment target in this chapter.
// The console entry point (DeployDemo.dpr) and the Windows Service variant
// (DeployServiceU.pas) both call ConfigureEngine, so the API they expose is
// byte-for-byte identical. Only the way the engine reaches the network
// differs.
//
// Authentication is intentionally left out of this deployment demo so the
// /health endpoint is freely pollable by orchestrators and reverse proxies.
// JWT is covered in Chapter 12.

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
  MVCFramework.Middleware.CORS,
  MVCFramework.Middleware.Compression;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  // Controllers
  AEngine.AddController(THomeController);
  AEngine.AddController(THealthController);
  AEngine.AddController(TPeopleController);

  // Middleware
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
  AEngine.AddMiddleware(TMVCCORSMiddleware.Create);
end;

end.
