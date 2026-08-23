// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program Ch16JsonRpcClient;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.Net.HttpClient,
  System.Net.URLClient,
  JsonDataObjects,
  MVCFramework.JSONRPC,
  MVCFramework.JSONRPC.Client;

const
  BASE_URL = 'http://localhost:8104';

procedure DemoRequest(const Executor: IMVCJSONRPCExecutor);
var
  lReq: IJSONRPCRequest;
  lResp: IJSONRPCResponse;
begin
  lReq := Executor.CreateRequest('Subtract', 1);
  lReq.Params.Add(42);
  lReq.Params.Add(17);
  lResp := Executor.ExecuteRequest('/jsonrpc', lReq);
  WriteLn('Subtract(42,17) = ', lResp.Result.AsInteger);
end;

procedure DemoNotification(const Executor: IMVCJSONRPCExecutor);
var
  lNotif: IJSONRPCNotification;
begin
  lNotif := Executor.CreateNotification('RegisterVisit');
  lNotif.Params.Add('Natasha');
  // A notification returns no result: fire and forget.
  Executor.ExecuteNotification('/jsonrpc', lNotif);
  WriteLn('Notification RegisterVisit(Natasha) sent');
end;

procedure DemoErrorHandling(const Executor: IMVCJSONRPCExecutor);
var
  lReq: IJSONRPCRequest;
  lResp: IJSONRPCResponse;
begin
  lReq := Executor.CreateRequest('Divide', 2);
  lReq.Params.Add(10);
  lReq.Params.Add(0);
  // When the server answers with an error object, the executor
  // raises EMVCJSONRPCRemoteException carrying code and message.
  try
    lResp := Executor.ExecuteRequest('/jsonrpc', lReq);
  except
    on E: EMVCJSONRPCRemoteException do
      WriteLn(Format('Error %d: %s',
        [E.ErrCode, E.ErrMessage]));
  end;
end;

function Login: String;
var
  lHttp: THTTPClient;
  lResp: IHTTPResponse;
  lEmpty: TStringStream;
  lJSON: TJDOJsonObject;
begin
  // POST credentials to /login and read the JWT from the response.
  lHttp := THTTPClient.Create;
  lEmpty := TStringStream.Create('');
  try
    lHttp.CustomHeaders['jwtusername'] := 'admin';
    lHttp.CustomHeaders['jwtpassword'] := 'admin';
    lResp := lHttp.Post(BASE_URL + '/login', lEmpty);
    // The JWT middleware returns the token in the JSON body.
    lJSON := TJDOJsonObject.Parse(lResp.ContentAsString)
      as TJDOJsonObject;
    try
      Result := lJSON.S['token'];
    finally
      lJSON.Free;
    end;
  finally
    lEmpty.Free;
    lHttp.Free;
  end;
end;

procedure DemoAuthenticated(const Token: String);
var
  lExecutor: IMVCJSONRPCExecutor;
  lReq: IJSONRPCRequest;
  lResp: IJSONRPCResponse;
begin
  lExecutor := TMVCJSONRPCExecutor.Create(BASE_URL);
  // Carry the JWT on every JSON-RPC call as a Bearer header.
  lExecutor.AddHTTPHeader(
    TNetHeader.Create('Authorization', 'Bearer ' + Token));
  lReq := lExecutor.CreateRequest('GetHero', 3);
  lReq.Params.Add('Spider-Man');
  lResp := lExecutor.ExecuteRequest('/jsonrpc', lReq);
  WriteLn('Authenticated GetHero -> ',
    lResp.ResultAsJSONObject.ToJSON(False));
end;

procedure Main;
var
  lExecutor: IMVCJSONRPCExecutor;
  lToken: String;
begin
  lExecutor := TMVCJSONRPCExecutor.Create(BASE_URL);

  // The OnReceiveHTTPResponse hook sees the raw HTTP response,
  // ideal for logging, tracing, or inspecting status and headers.
  lExecutor.SetOnReceiveHTTPResponse(
    procedure(HTTPResp: IHTTPResponse)
    begin
      WriteLn('[HTTP ', HTTPResp.StatusCode, '] ',
        HTTPResp.ContentAsString());
    end);

  WriteLn('--- Request ---');
  DemoRequest(lExecutor);
  WriteLn('--- Notification ---');
  DemoNotification(lExecutor);
  WriteLn('--- Error handling ---');
  DemoErrorHandling(lExecutor);
  WriteLn('--- Authenticated call ---');
  lToken := Login;
  DemoAuthenticated(lToken);
end;

begin
  try
    Main;
  except
    on E: Exception do
      WriteLn(E.ClassName, ': ', E.Message);
  end;
  WriteLn('Done. Press ENTER to exit.');
  ReadLn;
end.
