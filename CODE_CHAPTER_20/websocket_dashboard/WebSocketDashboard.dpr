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

// The dashboard has no inbound traffic to speak of. The server
// drives the conversation: every PeriodicMessageInterval ms the
// framework calls OnPeriodicMessage once per connected client and
// we hand back the JSON to push.
procedure ConfigureWebSocket(AServer: TMVCWebSocketServer);
begin
  AServer.OnLog := procedure(const AMessage: string)
    begin
      LogI('[WS] ' + AMessage);
    end;

  AServer.OnClientConnect := procedure(AClient: TWebSocketClient)
    begin
      LogI('Dashboard client connected: ' + AClient.ClientId);
      // Send one sample immediately so the page is never blank.
      AClient.SendText(gMetrics.Sample);
    end;

  AServer.OnClientDisconnect := procedure(AClient: TWebSocketClient)
    begin
      LogI('Dashboard client gone: ' + AClient.ClientId);
    end;

  // The timer fires for each client; the out parameter is the text
  // to deliver. Return an empty string to skip a tick.
  AServer.OnPeriodicMessage := procedure(AClient: TWebSocketClient;
    out AMessage: string)
    begin
      AMessage := gMetrics.Sample;
    end;

  // Push roughly every two seconds for every connected client.
  AServer.PeriodicMessageInterval := 2000;
end;

procedure RunServer(AHttpPort, AWebSocketPort: Integer);
var
  LEngine: TMVCEngine;
  LServer: IMVCServer;
  LWSServer: TMVCWebSocketServer;
begin
  LEngine := TMVCEngine.Create(
    procedure(Config: TMVCConfig)
    begin
      Config[TMVCConfigKey.DefaultContentType] :=
        dotEnv.Env('dmvc.default.content_type',
        TMVCConstants.DEFAULT_CONTENT_TYPE);
      Config[TMVCConfigKey.DefaultContentCharset] :=
        dotEnv.Env('dmvc.default.content_charset',
        TMVCConstants.DEFAULT_CONTENT_CHARSET);
      Config[TMVCConfigKey.AllowUnhandledAction] :=
        dotEnv.Env('dmvc.allow_unhandled_actions', 'false');
      Config[TMVCConfigKey.LoadSystemControllers] :=
        dotEnv.Env('dmvc.load_system_controllers', 'false');
      Config[TMVCConfigKey.ExposeServerSignature] :=
        dotEnv.Env('dmvc.expose_server_signature', 'false');
      Config[TMVCConfigKey.ExposeXPoweredBy] :=
        dotEnv.Env('dmvc.expose_x_powered_by', 'true');
    end);
  try
    ConfigureEngine(LEngine);

    LWSServer := TMVCWebSocketServer.Create(AWebSocketPort);
    try
      ConfigureWebSocket(LWSServer);
      LWSServer.Active := True;
      LogI(Format('WebSocket server on ws://localhost:%d/',
        [AWebSocketPort]));

      LServer := TMVCServerFactory.CreateIndyDirect(LEngine);
      LogI(Format('Dashboard on http://localhost:%d/',
        [AHttpPort]));
      LServer.RunAndWait(AHttpPort);
      LServer := nil;
    finally
      LWSServer.Free;
    end;
  finally
    LEngine.Free;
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
