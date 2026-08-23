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
  Controller.DemoU,
  Controller.MixedU,
  MVCFramework.Commons,
  MVCFramework.Middleware.Compression;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  // Controllers
  AEngine.AddController(TFunctionalActionsController);
  AEngine.AddController(TMixedApproachController);
  // Controllers - END

  // Middleware
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
  // Middleware - END
end;

end.
