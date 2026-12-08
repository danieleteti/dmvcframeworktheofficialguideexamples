// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program ServerIndyDirect;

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
  lEngine: TMVCEngine;
  lServer: IMVCIndyServer;
begin
  lEngine := TMVCEngine.Create(
    procedure(AConfig: TMVCConfig)
    begin
      AConfig[TMVCConfigKey.ServerName] := 'Indy direct';
    end);
  try
    ConfigureEngine(lEngine);
    lServer := TMVCServerFactory.CreateIndyDirect(lEngine);
    LogI('Starting on http://localhost:' + APort.ToString +
      ' (Indy direct). Press Ctrl+C to shut down.');
    lServer.RunAndWait(APort);
    lServer := nil;
  finally
    lEngine.Free;
  end;
end;

begin
  IsMultiThread := True;
  MVCSerializeNulls := True;
  Boot;
  LogI('** DMVCFramework Server ** build ' + DMVCFRAMEWORK_VERSION);
  try
    RunServer(8021);
  except
    on E: Exception do
      LogF(E.ClassName + ': ' + E.Message);
  end;
end.
