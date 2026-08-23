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
// Chapter 23 - HTTPS variant (Indy direct + TaurusTLS).
// Same Indy direct server as ServerIndyDirect, but TLS is switched on by
// adding MVCFramework.Server.HTTPS.TaurusTLS to the uses clause and wiring
// the configurator plus the cert/key files. Serves on port 8443.
// Generate the self-signed cert with the steps in README.md.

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
  EngineConfigU in 'EngineConfigU.pas';

{$R *.res}

procedure RunServer(APort: Integer);
var
  LEngine: TMVCEngine;
  LServer: IMVCIndyServer;
begin
  LEngine := TMVCEngine.Create(
    procedure(Config: TMVCConfig)
    begin
      Config[TMVCConfigKey.ServerName] := 'Indy direct (HTTPS)';
    end);
  try
    ConfigureEngine(LEngine);
    LServer := TMVCServerFactory.CreateIndyDirect(LEngine);
    LServer.HTTPSConfigurator := TaurusTLSIndyConfigurator();
    LServer.UseHTTPS := True;
    LServer.CertFile := TPath.Combine(AppPath, 'cert.pem');
    LServer.KeyFile := TPath.Combine(AppPath, 'key.pem');
    LogI('Starting on https://localhost:' + APort.ToString +
      ' (Indy + TaurusTLS). Press Ctrl+C to shut down.');
    LServer.RunAndWait(APort);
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
    RunServer(8443);
  except
    on E: Exception do
      LogF(E.ClassName + ': ' + E.Message);
  end;
end.
