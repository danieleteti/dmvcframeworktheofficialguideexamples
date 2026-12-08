// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program LoggingDemo;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.IOUtils,
  MVCFramework,
  MVCFramework.Logger,
  MVCFramework.DotEnv,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  MVCFramework.Signal,
  MVCFramework.Server.Intf,
  MVCFramework.Server.Factory,
  Controllers.OrdersU in 'Controllers.OrdersU.pas',
  LoggerSinksU in 'LoggerSinksU.pas',
  MetricsU in 'MetricsU.pas',
  HTTPFilters.MetricsU in 'HTTPFilters.MetricsU.pas',
  BootConfigU in 'BootConfigU.pas',
  EngineConfigU in 'EngineConfigU.pas';

{$R *.res}

procedure RegisterMetrics;
begin
  Metrics.RegisterCounter('orders_served_total',
    'Total orders successfully served.');
  Metrics.RegisterCounter('orders_cancelled_total',
    'Total orders cancelled.');
end;

procedure RunServer(APort: Integer);
var
  lEngine: TMVCEngine;
  lServer: IMVCServer;
begin
  lEngine := TMVCEngine.Create(
    procedure(AConfig: TMVCConfig)
    begin
      AConfig[TMVCConfigKey.DefaultContentType] :=
        dotEnv.Env('dmvc.default.content_type',
          TMVCConstants.DEFAULT_CONTENT_TYPE);
      AConfig[TMVCConfigKey.DefaultContentCharset] :=
        dotEnv.Env('dmvc.default.content_charset',
          TMVCConstants.DEFAULT_CONTENT_CHARSET);
      AConfig[TMVCConfigKey.AllowUnhandledAction] :=
        dotEnv.Env('dmvc.allow_unhandled_actions', 'false');
      AConfig[TMVCConfigKey.LoadSystemControllers] :=
        dotEnv.Env('dmvc.load_system_controllers', 'false');
      AConfig[TMVCConfigKey.ExposeServerSignature] :=
        dotEnv.Env('dmvc.expose_server_signature', 'false');
      AConfig[TMVCConfigKey.ServerName] := 'LoggingDemo';
    end);
  try
    ConfigureEngine(lEngine);
    lServer := TMVCServerFactory.CreateIndyDirect(lEngine);
    LogI('Starting on http://localhost:' + APort.ToString +
      ' (Indy Direct). Press Ctrl+C to shut down.');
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
  RegisterMetrics;

  LogI('** DMVCFramework Server ** build ' + DMVCFRAMEWORK_VERSION);

  try
    RunServer(dotEnv.Env('dmvc.server.port', 8122));
  except
    on E: Exception do
      LogF(E.ClassName + ': ' + E.Message);
  end;
end.
