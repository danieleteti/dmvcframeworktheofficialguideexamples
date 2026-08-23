// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit BootConfigU;

// Startup configuration: dotEnv, LoggerPro, DMVC profiler, TemplatePro
// context. Call Boot once, before any LogI/LogW/LogE call.

interface

procedure Boot;

implementation

uses
  System.SysUtils,
  LoggerPro,
  LoggerPro.Builder,
  LoggerPro.ConsoleAppender,
  LoggerPro.FileAppender,
  MVCFramework.Logger.ColorConsoleRenderer,
  TemplateProHelpersU,
  MVCFramework.DotEnv,
  MVCFramework.Commons,
  MVCFramework.Logger;

procedure ConfigDotEnv;
begin
  dotEnvConfigure(
    function: IMVCDotEnv
    begin
      Result := NewDotEnv
        .UseStrategy(TMVCDotEnvPriority.FileThenEnv)
        .Build(AppPath);
    end);
end;

procedure ConfigLogger;
var
  lBuilder: ILoggerProBuilder;
begin
  lBuilder := LoggerProBuilder
    .WithDefaultMinimumLevel(TLogType.Debug)
    .WriteToConsole
      .WithUTF8Output
      .WithRenderer(TMVCColorConsoleRenderer.Create)
      .Done
    .WriteToFile
      .WithLogsFolder(dotEnv.Env('logger.file.folder', 'logs'))
      .WithFileBaseName(
        dotEnv.Env('logger.file.basename', 'TemplateProSite'))
      .Done
    ;
  SetDefaultLogger(lBuilder.Build);
end;

procedure Boot;
begin
  ConfigDotEnv;
  ConfigLogger;
  TemplateProContextConfigure;
end;

end.
