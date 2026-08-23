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
// Chapter 23 - HTTP.sys variant (Windows kernel-mode).
// TMVCServerFactory.CreateHttpSys returns a server backed by the Windows
// HTTP Server API (the same stack IIS uses). Binding "localhost:PORT"
// works without admin; binding "+:PORT" needs a URL ACL (see README).

program ServerHttpSys;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  MVCFramework,
  MVCFramework.Logger,
  MVCFramework.Commons,
  MVCFramework.Signal,
  MVCFramework.Server.Intf,
  MVCFramework.Server.Factory,
  Controllers.PingU in 'Controllers.PingU.pas',
  BootConfigU in 'BootConfigU.pas',
  EngineConfigU in 'EngineConfigU.pas';

{$R *.res}

procedure RunServer(APort: Integer);
var
  LEngine: TMVCEngine;
  LServer: IMVCServer;
begin
  LEngine := TMVCEngine.Create(
    procedure(Config: TMVCConfig)
    begin
      Config[TMVCConfigKey.ServerName] := 'HTTP.sys';
    end);
  try
    ConfigureEngine(LEngine);
    LServer := TMVCServerFactory.CreateHttpSys(LEngine);
    LogI('Starting on http://localhost:' + APort.ToString +
      ' (HTTP.sys). Press Ctrl+C to shut down.');
    LServer.RunAndWait(APort, 'localhost');
    LServer := nil;
  finally
    LEngine.Free;
  end;
end;

begin
  IsMultiThread := True;
  MVCSerializeNulls := True;
  Boot;
  LogI('** DMVCFramework Server ** build ' + DMVCFRAMEWORK_VERSION);
  try
    RunServer(8025);
  except
    on E: Exception do
      LogF(E.ClassName + ': ' + E.Message);
  end;
end.
