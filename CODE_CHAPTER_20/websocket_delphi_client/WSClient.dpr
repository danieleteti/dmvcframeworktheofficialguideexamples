// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program WSClient;

// A native Delphi WebSocket CLIENT for the chat server in this chapter.
// It is the same conversation the browser has, driven from Delphi code
// through TMVCWebSocketClient. Start WebSocketChat first, then run this.

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  MVCFramework.WebSocket,         // TMVCWebSocketCloseCode
  MVCFramework.WebSocket.Client;  // TMVCWebSocketClient

type
  // The client's events are method pointers (`of object`), so the handlers
  // live on a small class rather than as anonymous functions.
  TChatClientHandler = class
  public
    procedure OnConnect(Sender: TMVCWebSocketClient);
    procedure OnText(Sender: TMVCWebSocketClient; const AMessage: string);
    procedure OnDisconnect(Sender: TMVCWebSocketClient;
      ACode: TMVCWebSocketCloseCode; const AReason: string);
    procedure OnError(Sender: TMVCWebSocketClient; const AError: Exception);
  end;

procedure TChatClientHandler.OnConnect(Sender: TMVCWebSocketClient);
begin
  Writeln('[client] connected to ', Sender.URL);
end;

procedure TChatClientHandler.OnText(Sender: TMVCWebSocketClient;
  const AMessage: string);
begin
  // Every broadcast the server fans out to the lobby arrives here, on the
  // client's receive thread.
  Writeln('[server] ', AMessage);
end;

procedure TChatClientHandler.OnDisconnect(Sender: TMVCWebSocketClient;
  ACode: TMVCWebSocketCloseCode; const AReason: string);
begin
  Writeln('[client] disconnected (', Integer(ACode), ' ', AReason, ')');
end;

procedure TChatClientHandler.OnError(Sender: TMVCWebSocketClient;
  const AError: Exception);
begin
  Writeln('[client] error: ', AError.Message);
end;

procedure Run;
var
  lClient: TMVCWebSocketClient;
  lHandler: TChatClientHandler;
begin
  lHandler := TChatClientHandler.Create;
  // Announce a name through the Sec-WebSocket-Protocol header, exactly as the
  // browser client does. The chat server strips the "chat-" prefix and uses
  // the rest as the username. Omit the second argument to connect anonymously
  // (the server then falls back to naming the client by its IP).
  lClient := TMVCWebSocketClient.Create('ws://localhost:8920/', 'chat-Daniele');
  try
    lClient.OnConnect := lHandler.OnConnect;
    lClient.OnTextMessage := lHandler.OnText;
    lClient.OnDisconnect := lHandler.OnDisconnect;
    lClient.OnError := lHandler.OnError;

    lClient.Connect;            // returns immediately; a receive thread runs
    Sleep(500);

    lClient.SendText('Hello from a Delphi client');
    Sleep(400);
    lClient.SendText('WebSockets are full duplex');
    Sleep(1500);               // let the broadcasts come back

    lClient.Disconnect;
  finally
    lClient.Free;
    lHandler.Free;
  end;
end;

begin
  try
    Run;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
  Writeln('Done. Press ENTER to quit.');
  Readln;
end.
