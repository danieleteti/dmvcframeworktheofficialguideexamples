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

// Startup configuration: dotEnv, LoggerPro multi-sink, DMVC profiler.
// Call Boot once, before any LogI/LogW/LogE call. The logger fans every
// log row out to three sinks at once: the console, a rolling file, and a
// SQLite database.

interface

procedure Boot;

implementation

uses
  System.SysUtils,
  System.IOUtils,
  LoggerPro,
  LoggerPro.Builder,
  LoggerPro.ConsoleAppender,
  LoggerPro.FileAppender,
  LoggerSinksU,
  MVCFramework.Logger.ColorConsoleRenderer,
  MVCFramework.DotEnv,
  MVCFramework.Commons,
  MVCFramework.Logger;

{ --- private ---------------------------------------------------------------- }

procedure ConfigDotEnv;
begin
  // .UseLogger intentionally omitted: the dotEnv fallback calls LogI, which
  // would create a default logger before ConfigLogger installs the
  // configured one.
  dotEnvConfigure(
    function: IMVCDotEnv
    begin
      Result := NewDotEnv
                 .UseStrategy(TMVCDotEnvPriority.FileThenEnv)
                 .UseProfile('test')
                 .UseProfile('prod')
                 .Build(AppPath);
    end);
end;

procedure ConfigLogger;
var
  lBuilder: ILoggerProBuilder;
  lDBFile: string;
begin
  lDBFile := TPath.Combine(AppPath,
    dotEnv.Env('logger.db.file', 'logs.db'));

  lBuilder := LoggerProBuilder
    .WithDefaultMinimumLevel(TLogType.Debug)
    .WriteToConsole
      .WithUTF8Output
      .WithRenderer(TMVCColorConsoleRenderer.Create)
      .Done
    .WriteToFile
      .WithLogsFolder(dotEnv.Env('logger.file.folder', 'logs'))
      .WithFileBaseName(dotEnv.Env('logger.file.basename',
        'LoggingDemo'))
      .WithMaxFileSizeInKB(dotEnv.Env('logger.file.max_kb', 10000))
      .WithMaxBackupFiles(dotEnv.Env('logger.file.max_backups', 5))
      .Done
    // The database sink is a custom appender (see LoggerSinksU). It only
    // records Warning and above, so the noisy Debug/Info traffic stays in
    // the file while the DB keeps the rows worth alerting on.
    .WriteToFilteredAppender(
        TLoggerProSQLiteAppender.Create(lDBFile))
      .WithFilter(
        function(ALogItem: TLogItem): Boolean
        begin
          Result := ALogItem.LogType >= TLogType.Warning;
        end)
      .Done
    ;

  SetDefaultLogger(lBuilder.Build);
end;

procedure ConfigProfiler;
begin
{$IF CompilerVersion >= 34} // SYDNEY+
  if dotEnv.Env('dmvc.profiler.enabled', False) then
  begin
    Profiler.ProfileLogger := Log;
    Profiler.WarningThreshold :=
      dotEnv.Env('dmvc.profiler.warning_threshold', 1000);
    Profiler.LogsOnlyIfOverThreshold :=
      dotEnv.Env('dmvc.profiler.logs_only_over_threshold', True);
  end;
{$ENDIF}
end;

{ --- public ----------------------------------------------------------------- }

procedure Boot;
begin
  ConfigDotEnv;
  ConfigLogger;
  ConfigProfiler;
end;

end.
