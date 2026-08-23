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
  // No controllers here: this HTTP engine only serves the static
  // HTML/JS chat client. The real-time channel is the WebSocket
  // server, which listens on its own port.
  AEngine.AddMiddleware(
    TMVCStaticFilesMiddleware.Create(
      '/',                                  // serve from the root URL
      TPath.Combine(AppPath, 'www'),        // document root
      'index.html'));                       // default document
end;

end.
