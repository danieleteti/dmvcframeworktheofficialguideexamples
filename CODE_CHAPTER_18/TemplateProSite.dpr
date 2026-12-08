// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program TemplateProSite;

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
  Controllers.WebU in 'Controllers.WebU.pas',
  Controllers.DemoU in 'Controllers.DemoU.pas',
  EntitiesU in 'EntitiesU.pas',
  ServicesU in 'ServicesU.pas',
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
      Config[TMVCConfigKey.DefaultViewFileExtension] :=
        dotEnv.Env('dmvc.default.view_file_extension', 'html');
      Config[TMVCConfigKey.ViewPath] :=
        dotEnv.Env('dmvc.view_path',
          TPath.Combine(AppPath, 'templates'));
      Config[TMVCConfigKey.ViewCache] :=
        dotEnv.Env('dmvc.view_cache', 'false');
      Config[TMVCConfigKey.ViewCacheCheckChanges] :=
        dotEnv.Env('dmvc.view_cache_check_changes', 'false');
      Config[TMVCConfigKey.LoadSystemControllers] :=
        dotEnv.Env('dmvc.load_system_controllers', 'false');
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
    RegisterServices(DefaultMVCServiceContainer);
    DefaultMVCServiceContainer.Build;

    RunServer(dotEnv.Env('dmvc.server.port', 8916));
  except
    on E: Exception do
      LogF(E.ClassName + ': ' + E.Message);
  end;
end.
