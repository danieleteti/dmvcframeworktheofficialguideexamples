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

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  MVCFramework.WebSocket,
  MVCFramework.WebSocket.Client;

type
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
  lClient := TMVCWebSocketClient.Create('ws://localhost:8920/', 'chat-Daniele');
  try
    lClient.OnConnect := lHandler.OnConnect;
    lClient.OnTextMessage := lHandler.OnText;
    lClient.OnDisconnect := lHandler.OnDisconnect;
    lClient.OnError := lHandler.OnError;

    lClient.Connect;
    Sleep(500);

    lClient.SendText('Hello from a Delphi client');
    Sleep(400);
    lClient.SendText('WebSockets are full duplex');
    Sleep(1500);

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
