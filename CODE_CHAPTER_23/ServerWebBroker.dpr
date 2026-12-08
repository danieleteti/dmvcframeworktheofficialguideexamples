// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program ServerWebBroker;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  Web.WebReq,
  MVCFramework,
  MVCFramework.Logger,
  MVCFramework.Commons,
  MVCFramework.Server.Intf,
  MVCFramework.Server.Factory,
  Controllers.PingU in 'Controllers.PingU.pas',
  BootConfigU in 'BootConfigU.pas',
  EngineConfigU in 'EngineConfigU.pas',
  MainWM in 'MainWM.pas'  ;

{$R *.res}

procedure RunServer(APort: Integer);
var
  lServer: IMVCServer;
begin
  lServer := TMVCServerFactory.CreateWebBroker(
    procedure(AConfig: TMVCConfig)
    begin
      AConfig[TMVCConfigKey.ServerName] := 'WebBroker';
    end,
    ConfigureEngine);
  LogI('Starting on http://localhost:' + APort.ToString +
    ' (WebBroker). Press Ctrl+C to shut down.');
  lServer.RunAndWait(APort);
  lServer := nil;
end;

begin
  IsMultiThread := True;
  MVCSerializeNulls := True;
  Boot;
  LogI('** DMVCFramework Server ** build ' + DMVCFRAMEWORK_VERSION);
  try
    RunServer(8024);
  except
    on E: Exception do
      LogF(E.ClassName + ': ' + E.Message);
  end;
end.
