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
  Controllers.PeopleU,
  MVCFramework.Commons,
  MVCFramework.Filters;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  AEngine.AddController(THomeController);
  AEngine.AddController(TPeopleController);

  AEngine.Use(CORSHTTPFilter('*'));
  AEngine.Use(CompressionHTTPFilter(1024));
end;

end.
