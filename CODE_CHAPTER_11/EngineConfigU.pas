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
  Controllers.CatalogU,
  BootConfigU,
  MVCFramework.Commons,
  MVCFramework.Filters,
  MVCFramework.Filters.ActiveRecord,
  System.SysUtils;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  AEngine.AddController(THomeController);
  AEngine.AddController(TCatalogController);

  AEngine.Use(CORSHTTPFilter('*'));
  AEngine.Use(CompressionHTTPFilter(1024));
  AEngine.Use(ActiveRecordHTTPFilter(CON_DEF_NAME, ''));
end;

end.
