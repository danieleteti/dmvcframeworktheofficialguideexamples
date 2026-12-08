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
  System.IOUtils,
  MVCFramework.Commons,
  MVCFramework.Filters;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  AEngine.Use(FileServerBundle(
    '/',
    TPath.Combine(AppPath, 'www')));
end;

end.
