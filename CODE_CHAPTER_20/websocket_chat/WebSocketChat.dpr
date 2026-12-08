// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program WebSocketChat;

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
  ChatRoomU in 'ChatRoomU.pas';

{$R *.res}

const
  LOBBY = 'lobby';

var
  gRoom: TChatRoom;

procedure ConfigureWebSocket(AServer: TMVCWebSocketServer);
begin
  AServer.MaxPayloadLength := 64 * 1024;

  AServer.OnLog := procedure(const AMessage: string)
    begin
      LogI('[WS] ' + AMessage);
    end;

  AServer.OnClientConnect := procedure(AClient: TWebSocketClient)
    var
      LLine: string;
    begin
      AClient.Username := AClient.ClientId;
      AClient.JoinGroup(LOBBY);

      for LLine in gRoom.Snapshot do
        AClient.SendText(LLine);

      AClient.SendToGroup(LOBBY,
        Format('[SERVER]: %s joined the chat (%d online)',
          [AClient.Username, AClient.ConnectedUsersCount]));
    end;

  AServer.OnMessage := procedure(AClient: TWebSocketClient;
    const AMessage: string)
    var
      LLine: string;
    begin
      LLine := Format('[%s]: %s', [AClient.Username, AMessage]);
      gRoom.Add(LLine);
      AClient.SendToGroup(LOBBY, LLine);
    end;

  AServer.OnClientDisconnect := procedure(AClient: TWebSocketClient)
    begin
      AClient.SendToGroup(LOBBY,
        Format('[SERVER]: %s left the chat (%d online)',
          [AClient.Username, AClient.ConnectedUsersCount - 1]));
    end;

  AServer.OnError := procedure(AClient: TWebSocketClient;
    const AError: string)
    begin
      LogE(Format('[WS] error from %s: %s',
        [AClient.Username, AError]));
    end;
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
      LogI(Format('HTTP client on http://localhost:%d/',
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

  LogI('** DMVCFramework Server ** build ' + DMVCFRAMEWORK_VERSION);

  gRoom := TChatRoom.Create;
  try
    try
      RunServer(
        dotEnv.Env('dmvc.server.port', 8918),
        dotEnv.Env('dmvc.websocket.port', 8920));
    except
      on E: Exception do
        LogF(E.ClassName + ': ' + E.Message);
    end;
  finally
    gRoom.Free;
  end;
end.
