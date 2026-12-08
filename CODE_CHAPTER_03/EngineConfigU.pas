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
  MVCFramework.Filters;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  AEngine.AddController(TFunctionalActionsController);
  AEngine.AddController(TMixedApproachController);

  AEngine.Use(CompressionHTTPFilter(1024));
end;

end.
