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
  Controllers.ProductsU,
  MVCFramework.Commons,
  MVCFramework.Filters,
  MVCFramework.Filters.ActiveRecord,
  ConnectionU,
  System.SysUtils;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  AEngine.AddController(TProductsController);

  AEngine.Use(ActiveRecordHTTPFilter(CON_DEF_NAME, ''));
  AEngine.Use(CompressionHTTPFilter());
end;

end.
