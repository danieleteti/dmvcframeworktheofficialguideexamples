// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program Ch31LibraryApp;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.IOUtils,
  MVCFramework.MCP.TransportConf,
  MVCFramework,
  MVCFramework.Logger,
  MVCFramework.DotEnv,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  MVCFramework.Server.Intf,
  MVCFramework.Server.Factory,
  MVCFramework.MCP.Server,
  MVCFramework.MCP.Stdio,
  BootConfigU in 'BootConfigU.pas',
  ConnectionU in 'ConnectionU.pas',
  LibraryServiceU in 'LibraryServiceU.pas',
  StaffAuthU in 'StaffAuthU.pas',
  AgentConfigU in 'AgentConfigU.pas',
  Tools.LibraryU in 'Tools.LibraryU.pas',
  Controllers.AssistantU in 'Controllers.AssistantU.pas',
  EngineConfigU in 'EngineConfigU.pas';

{$R *.res}

procedure RunMCPStdio;
var
  lTransport: TMCPStdioTransport;
begin
  TMCPServer.Instance.ServerName := 'Ch31LibraryApp';
  TMCPServer.Instance.ServerVersion := '1.0.0';
  lTransport := TMCPStdioTransport.Create(TMCPServer.Instance);
  try
    lTransport.Run;
  finally
    lTransport.Free;
  end;
end;

procedure RunServer(APort: Integer);
var
  lEngine: TMVCEngine;
  lServer: IMVCServer;
begin
  lEngine := TMVCEngine.Create(
    procedure(AConfig: TMVCConfig)
    begin
      AConfig[TMVCConfigKey.DefaultContentType] := TMVCMediaType.APPLICATION_JSON;
      AConfig[TMVCConfigKey.DefaultContentCharset] := TMVCConstants.DEFAULT_CONTENT_CHARSET;
      AConfig[TMVCConfigKey.ExposeServerSignature] := 'false';
      AConfig[TMVCConfigKey.ExposeXPoweredBy] := 'false';
    end);
  try
    ConfigureEngine(lEngine);
    lServer := TMVCServerFactory.CreateIndyDirect(lEngine);
    LogI('Ch31LibraryApp on http://localhost:' + APort.ToString +
      ' (Indy Direct). Press Ctrl+C to shut down.');
    lServer.RunAndWait(APort, 'localhost');
    lServer := nil;
  finally
    lEngine.Free;
  end;
end;

begin
  IsMultiThread := True;
  MVCSerializeNulls := True;
  if MCPTransportIsStdio then
  begin
    SetCurrentDir(AppPath);
    Boot('Ch31LibraryApp.stdio', False);
  end
  else
    Boot('Ch31LibraryApp', True);
  try
    CreatePostgresConnectionDef;
    TLibraryService.EnsureSchema;
    if MCPTransportIsStdio then
      RunMCPStdio
    else
      RunServer(dotEnv.Env('dmvc.server.port', 9321));
  except
    on E: Exception do
    begin
      LogF(E.ClassName + ': ' + E.Message);
      ExitCode := 1;
    end;
  end;
end.
