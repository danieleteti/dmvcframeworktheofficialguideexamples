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
  Controllers.BooksU,
  MVCFramework.Commons,
  MVCFramework.Filters,
  System.SysUtils;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  AEngine.AddController(TBooksController);

  AEngine.Use(CORSHTTPFilter());
  AEngine.Use(CompressionHTTPFilter());
end;

end.
