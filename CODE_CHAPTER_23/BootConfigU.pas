// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************
//
// Minimal startup configuration shared by every Chapter 23 variant:
// dotEnv + a console logger. Call Boot once, before any LogI call.

unit BootConfigU;

interface

procedure Boot;

implementation

uses
  LoggerPro,
  LoggerPro.Builder,
  MVCFramework.Logger.ColorConsoleRenderer,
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
      .Done;
  SetDefaultLogger(lBuilder.Build);
end;

procedure Boot;
begin
  ConfigDotEnv;
  ConfigLogger;
end;

end.
