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
  DemoController,
  Controllers.PatrolsU,
  MVCFramework.Commons,
  MVCFramework.Filters;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  AEngine.AddController(THomeController);
  AEngine.AddController(THeroesController);
  AEngine.AddController(THeroSearchesController);
  AEngine.AddController(TPatrolsController);
  AEngine.AddController(TMissionsController);

  AEngine.Use(CORSHTTPFilter('*', False, '', 'Content-Type,Authorization',
    'GET,POST,PUT,DELETE,PATCH,OPTIONS,QUERY'));
  AEngine.Use(CompressionHTTPFilter(1024));
end;

end.
