// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program HtmxTodo;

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
  Controllers.TodoU in 'Controllers.TodoU.pas',
  EntitiesU in 'EntitiesU.pas',
  TodoRepositoryU in 'TodoRepositoryU.pas',
  TemplateProHelpersU in 'TemplateProHelpersU.pas',
  BootConfigU in 'BootConfigU.pas',
  EngineConfigU in 'EngineConfigU.pas';

{$R *.res}

procedure RunServer(aPort: Integer);
var
  LEngine: TMVCEngine;
  LServer: IMVCServer;
begin
  LEngine := TMVCEngine.Create(
    procedure(Config: TMVCConfig)
    begin
      Config[TMVCConfigKey.DefaultContentType] :=
        dotEnv.Env('dmvc.default.content_type',
          TMVCMediaType.TEXT_HTML);
      Config[TMVCConfigKey.DefaultContentCharset] :=
        dotEnv.Env('dmvc.default.content_charset',
          TMVCConstants.DEFAULT_CONTENT_CHARSET);
      Config[TMVCConfigKey.AllowUnhandledAction] :=
        dotEnv.Env('dmvc.allow_unhandled_actions', 'false');
      Config[TMVCConfigKey.LoadSystemControllers] :=
        dotEnv.Env('dmvc.load_system_controllers', 'false');
      Config[TMVCConfigKey.DefaultViewFileExtension] :=
        dotEnv.Env('dmvc.default.view_file_extension', 'html');
      Config[TMVCConfigKey.ViewPath] :=
        dotEnv.Env('dmvc.view_path',
          TPath.Combine(AppPath, 'templates'));
      Config[TMVCConfigKey.ViewCache] :=
        dotEnv.Env('dmvc.view_cache', 'false');
      Config[TMVCConfigKey.ExposeServerSignature] :=
        dotEnv.Env('dmvc.expose_server_signature', 'false');
      Config[TMVCConfigKey.ExposeXPoweredBy] :=
        dotEnv.Env('dmvc.expose_x_powered_by', 'true');
      Config[TMVCConfigKey.MaxRequestSize] :=
        dotEnv.Env('dmvc.max_request_size',
          IntToStr(TMVCConstants.DEFAULT_MAX_REQUEST_SIZE));
    end);
  try
    ConfigureEngine(LEngine);
    LServer := TMVCServerFactory.CreateIndyDirect(LEngine);
    LogI('Starting on http://localhost:' + APort.ToString +
      ' (Indy Direct). Press Ctrl+C to shut down.');
    LServer.RunAndWait(APort);
    LServer := nil;
  finally
    LEngine.Free;
  end;
end;

begin
  IsMultiThread := True;

  MVCSerializeNulls := True;
  Boot;

  LogI('** DMVCFramework Server ** build ' + DMVCFRAMEWORK_VERSION);

  try
    RunServer(dotEnv.Env('dmvc.server.port', 8917));
  except
    on E: Exception do
      LogF(E.ClassName + ': ' + E.Message);
  end;
end.
