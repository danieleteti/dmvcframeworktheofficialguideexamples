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

// Wire the WebSocket lifecycle handlers. Each connecting client
// has already announced its name through the Sec-WebSocket-Protocol
// header, so the framework hands it to us as ClientId.
procedure ConfigureWebSocket(AServer: TMVCWebSocketServer);
begin
  AServer.OnLog := procedure(const AMessage: string)
    begin
      LogI('[WS] ' + AMessage);
    end;

  // A client connected: name it, drop it into the lobby group,
  // replay the recent history to it, then announce the arrival to
  // everyone in the group.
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

  // A text message arrived: format it, remember it, and fan it out
  // to the whole group (the sender included, so its own line is
  // echoed back from the server).
  AServer.OnMessage := procedure(AClient: TWebSocketClient;
    const AMessage: string)
    var
      LLine: string;
    begin
      LLine := Format('[%s]: %s', [AClient.Username, AMessage]);
      gRoom.Add(LLine);
      AClient.SendToGroup(LOBBY, LLine);
    end;

  // A client left: tell the remaining members of the group.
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
      LogI(Format('HTTP client on http://localhost:%d/',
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
