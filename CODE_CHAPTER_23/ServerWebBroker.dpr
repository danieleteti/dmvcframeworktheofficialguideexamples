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
// Chapter 23 - WebBroker variant.
// TMVCServerFactory.CreateWebBroker drives the classic TWebModule model
// (a TIdHTTPWebBrokerBridge in front of a per-module TMVCEngine). The
// factory builds and owns the module for us, so we pass two callbacks:
//   - the config action (TMVCConfig values)
//   - the engine config (controllers and middleware: ConfigureEngine)
// MainWM.pas/.dfm in this project shows the hand-written WebModule that
// the factory automates.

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
  MainWM in 'MainWM.pas' {MainWebModule: TWebModule};

{$R *.res}

procedure RunServer(APort: Integer);
var
  LServer: IMVCServer;
begin
  LServer := TMVCServerFactory.CreateWebBroker(
    procedure(Config: TMVCConfig)
    begin
      Config[TMVCConfigKey.ServerName] := 'WebBroker';
    end,
    ConfigureEngine);
  LogI('Starting on http://localhost:' + APort.ToString +
    ' (WebBroker). Press Ctrl+C to shut down.');
  LServer.RunAndWait(APort);
  LServer := nil;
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
