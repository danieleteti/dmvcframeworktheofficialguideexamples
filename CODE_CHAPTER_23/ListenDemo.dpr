// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program ListenDemo;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  MVCFramework,
  MVCFramework.Logger,
  MVCFramework.Commons,
  MVCFramework.Server.Intf,
  MVCFramework.Server.Factory,
  Controllers.PingU in 'Controllers.PingU.pas',
  BootConfigU in 'BootConfigU.pas',
  EngineConfigU in 'EngineConfigU.pas';

{$R *.res}

procedure Run(const ABackend, AHost: string);
var
  lEngine: TMVCEngine;
  lServer: IMVCServer;
begin
  lEngine := nil;
  if ABackend = 'webbroker' then
    lServer := TMVCServerFactory.CreateWebBroker(
      procedure(AConfig: TMVCConfig)
      begin
        AConfig[TMVCConfigKey.ServerName] := 'WebBroker';
      end,
      ConfigureEngine)
  else
  begin
    lEngine := TMVCEngine.Create(
      procedure(AConfig: TMVCConfig)
      begin
        AConfig[TMVCConfigKey.ServerName] := 'Indy direct';
      end);
    ConfigureEngine(lEngine);
    lServer := TMVCServerFactory.CreateIndyDirect(lEngine);
  end;
  try
    lServer.Listen(9291, AHost);
    LogI('Phase 1: Listen(9291, ''' + AHost + ''')');
    lServer.Listen(9299, '0.0.0.0');
    LogI('Phase 1: second Listen(9299, ''0.0.0.0'') ignored');
    Sleep(5000);

    lServer.Stop;
    lServer.Listen(9292, '0.0.0.0');
    LogI('Phase 2: Stop, then Listen(9292, ''0.0.0.0'')');
    Sleep(5000);
    lServer.Stop;
  finally
    lServer := nil;
    lEngine.Free;
  end;
end;

var
  lBackend, lHost: string;
begin
  IsMultiThread := True;
  Boot;
  lBackend := 'indy';
  lHost := 'localhost';
  if ParamCount >= 1 then
    lBackend := LowerCase(ParamStr(1));
  if ParamCount >= 2 then
    lHost := ParamStr(2);
  try
    Run(lBackend, lHost);
  except
    on E: Exception do
      LogF(E.ClassName + ': ' + E.Message);
  end;
end.
