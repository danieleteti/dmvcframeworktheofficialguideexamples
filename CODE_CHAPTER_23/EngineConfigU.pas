// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************
//
// Shared engine configuration for Chapter 23. ConfigureEngine adds the
// SAME controller regardless of which server backend is wired up around
// the engine. WebBroker calls this through a TMVCEngineConfigProc; the
// other variants call it directly with their own engine instance.

unit EngineConfigU;

interface

uses
  MVCFramework;

procedure ConfigureEngine(AEngine: TMVCEngine);

implementation

uses
  Controllers.PingU;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  AEngine.AddController(TPingController);
end;

end.
