// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program ServerHttpsIndy;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.IOUtils,
  MVCFramework,
  MVCFramework.Logger,
  MVCFramework.Commons,
  MVCFramework.Signal,
  MVCFramework.Server.Intf,
  MVCFramework.Server.Factory,
  MVCFramework.Server.HTTPS.TaurusTLS,
  Controllers.PingU in 'Controllers.PingU.pas',
  BootConfigU in 'BootConfigU.pas',
  EngineConfigU in 'EngineConfigU.pas',
  HttpsOwnHandlerU in 'HttpsOwnHandlerU.pas';

{$R *.res}

procedure RunServer(APort: Integer);
var
  lEngine: TMVCEngine;
  lServer: IMVCIndyServer;
begin
  lEngine := TMVCEngine.Create(
    procedure(AConfig: TMVCConfig)
    begin
      AConfig[TMVCConfigKey.ServerName] := 'Indy direct (HTTPS)';
    end);
  try
    ConfigureEngine(lEngine);
    lServer := TMVCServerFactory.CreateIndyDirect(lEngine);
    lServer.HTTPSConfigurator := TaurusTLSIndyConfigurator();
    lServer.UseHTTPS := True;
    lServer.CertFile := TPath.Combine(AppPath, 'cert.pem');
    lServer.KeyFile := TPath.Combine(AppPath, 'key.pem');
    if FindCmdLineSwitch('tls13') then
      lServer.HTTPSConfigurator := TLS13IndyConfigurator();
    LogI('Starting on https://localhost:' + APort.ToString +
      ' (Indy + TaurusTLS). Press Ctrl+C to shut down.');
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
    RunServer(8443);
  except
    on E: Exception do
    begin
      LogF(E.ClassName + ': ' + E.Message);
      ExitCode := 1;
    end;
  end;
end.
