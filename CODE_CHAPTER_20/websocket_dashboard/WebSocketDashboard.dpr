// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program WebSocketDashboard;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  MVCFramework,
  MVCFramework.Logger,
  MVCFramework.DotEnv,
  MVCFramework.Commons,
  MVCFramework.Signal,
  MVCFramework.Server.Intf,
  MVCFramework.Server.Factory,
  MVCFramework.WebSocket,
  MVCFramework.WebSocket.Server,
  BootConfigU in 'BootConfigU.pas',
  EngineConfigU in 'EngineConfigU.pas',
  MetricsU in 'MetricsU.pas';

{$R *.res}

var
  gMetrics: TMetrics;

procedure ConfigureWebSocket(AServer: TMVCWebSocketServer);
begin
  AServer.OnLog := procedure(const AMessage: string)
    begin
      LogI('[WS] ' + AMessage);
    end;

  AServer.OnClientConnect := procedure(AClient: TWebSocketClient)
    begin
      LogI('Dashboard client connected: ' + AClient.ClientId);
      AClient.SendText(gMetrics.Sample);
    end;

  AServer.OnClientDisconnect := procedure(AClient: TWebSocketClient)
    begin
      LogI('Dashboard client gone: ' + AClient.ClientId);
    end;

  AServer.OnPeriodicMessage := procedure(AClient: TWebSocketClient;
    out AMessage: string)
    begin
      AMessage := gMetrics.Sample;
    end;

  AServer.PeriodicMessageInterval := 2000;
end;

procedure RunServer(AHttpPort, AWebSocketPort: Integer);
var
  lEngine: TMVCEngine;
  lServer: IMVCServer;
  lWSServer: TMVCWebSocketServer;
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
      AConfig[TMVCConfigKey.ExposeXPoweredBy] :=
        dotEnv.Env('dmvc.expose_x_powered_by', 'true');
    end);
  try
    ConfigureEngine(lEngine);

    lWSServer := TMVCWebSocketServer.Create(AWebSocketPort);
    try
      ConfigureWebSocket(lWSServer);
      lWSServer.Active := True;
      LogI(Format('WebSocket server on ws://localhost:%d/',
        [AWebSocketPort]));

      lServer := TMVCServerFactory.CreateIndyDirect(lEngine);
      LogI(Format('Dashboard on http://localhost:%d/',
        [AHttpPort]));
      lServer.RunAndWait(AHttpPort);
      lServer := nil;
    finally
      lWSServer.Free;
    end;
  finally
    lEngine.Free;
  end;
end;

begin
  IsMultiThread := True;
  MVCSerializeNulls := True;
  Boot;
  Randomize;

  LogI('** DMVCFramework Server ** build ' + DMVCFRAMEWORK_VERSION);

  gMetrics := TMetrics.Create;
  try
    try
      RunServer(
        dotEnv.Env('dmvc.server.port', 8919),
        dotEnv.Env('dmvc.websocket.port', 8921));
    except
      on E: Exception do
        LogF(E.ClassName + ': ' + E.Message);
    end;
  finally
    gMetrics.Free;
  end;
end.
