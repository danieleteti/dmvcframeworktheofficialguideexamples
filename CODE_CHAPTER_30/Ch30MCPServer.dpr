// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program Ch30MCPServer;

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
  MVCFramework.Container,
  ServicesU in 'ServicesU.pas',
  MVCFramework.MCP.Server,
  MVCFramework.MCP.Stdio,
  MVCFramework.MCP.TransportConf,
  Tools.SampleU in 'Tools.SampleU.pas',
  Resources.SampleU in 'Resources.SampleU.pas',
  Prompts.SampleU in 'Prompts.SampleU.pas',
  ConnectionU in 'ConnectionU.pas',
  Tools.LibraryU in 'Tools.LibraryU.pas',
  Resources.LibraryU in 'Resources.LibraryU.pas',
  Prompts.LibraryU in 'Prompts.LibraryU.pas',
  BootConfigU in 'BootConfigU.pas',
  EngineConfigU in 'EngineConfigU.pas';

{$R *.res}

procedure RunMCPStdio;
var
  lTransport: TMCPStdioTransport;
begin
  TMCPServer.Instance.ServerName := 'Ch30MCPServer';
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
      AConfig[TMVCConfigKey.DefaultContentType] := dotEnv.Env('dmvc.default.content_type', TMVCConstants.DEFAULT_CONTENT_TYPE);
      AConfig[TMVCConfigKey.DefaultContentCharset] := dotEnv.Env('dmvc.default.content_charset', TMVCConstants.DEFAULT_CONTENT_CHARSET);
      AConfig[TMVCConfigKey.AllowUnhandledAction] := dotEnv.Env('dmvc.allow_unhandled_actions', 'false');
      AConfig[TMVCConfigKey.LoadSystemControllers] := dotEnv.Env('dmvc.load_system_controllers', 'false');
      AConfig[TMVCConfigKey.DefaultViewFileExtension] := dotEnv.Env('dmvc.default.view_file_extension', 'html');
      AConfig[TMVCConfigKey.ViewPath] := dotEnv.Env('dmvc.view_path', TPath.Combine(AppPath, 'templates'));
      AConfig[TMVCConfigKey.MaxEntitiesRecordCount] := dotEnv.Env('dmvc.max_entities_record_count', IntToStr(TMVCConstants.MAX_RECORD_COUNT));
      AConfig[TMVCConfigKey.ExposeServerSignature] := dotEnv.Env('dmvc.expose_server_signature', 'false');
      AConfig[TMVCConfigKey.ExposeXPoweredBy] := dotEnv.Env('dmvc.expose_x_powered_by', 'false');
      AConfig[TMVCConfigKey.MaxRequestSize] := dotEnv.Env('dmvc.max_request_size', IntToStr(TMVCConstants.DEFAULT_MAX_REQUEST_SIZE));
    end);
  try
    ConfigureEngine(lEngine);
    lServer := TMVCServerFactory.CreateIndyDirect(lEngine);
    LogI('Starting on http://' + dotEnv.Env('mcp.http.host', 'localhost') + ':' + APort.ToString +
      ' (Indy Direct). Press Ctrl+C to shut down.');
    lServer.RunAndWait(APort, dotEnv.Env('mcp.http.host', 'localhost'));
    lServer := nil;
  finally
    lEngine.Free;
  end;
end;

begin
  IsMultiThread := True;

  MVCSerializeNulls := True;
  MCPDefaultTransportStdio;
  if MCPTransportIsStdio then
    SetCurrentDir(AppPath);
  Boot;

  LogI('** DMVCFramework Server ** build ' + DMVCFRAMEWORK_VERSION);

  try
    CreatePostgresConnectionDef;
    RegisterServices(DefaultMVCServiceContainer);
    DefaultMVCServiceContainer.Build;

    if MCPTransportIsStdio then
      RunMCPStdio
    else
      RunServer(dotEnv.Env('dmvc.server.port', 8080));
  except
    on E: Exception do
    begin
      LogF(E.ClassName + ': ' + E.Message);
      ExitCode := 1;
    end;
  end;
end.
