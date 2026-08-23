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
  MVCFramework.Middleware.StaticFiles;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  // The HTTP engine only serves the static dashboard page. The
  // live values arrive over the WebSocket server on its own port.
  AEngine.AddMiddleware(
    TMVCStaticFilesMiddleware.Create(
      '/',
      TPath.Combine(AppPath, 'www'),
      'index.html'));
end;

end.
