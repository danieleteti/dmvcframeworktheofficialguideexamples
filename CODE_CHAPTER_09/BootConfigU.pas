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

interface

procedure Boot;

const
  CON_DEF_NAME = 'municipal_library';

implementation

uses
  System.SysUtils,
  System.Classes,
  FireDAC.Comp.Client,
  LoggerPro,
  LoggerPro.Builder,
  LoggerPro.ConsoleAppender,
  LoggerPro.FileAppender,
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
                 .UseProfile('test')
                 .UseProfile('prod')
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
        dotEnv.Env('logger.file.basename', 'Ch09ActiveRecordDemo'))
      .WithMaxFileSizeInKB(dotEnv.Env('logger.file.max_kb', 10000))
      .WithMaxBackupFiles(dotEnv.Env('logger.file.max_backups', 5))
      .Done
    ;
  SetDefaultLogger(lBuilder.Build);
end;

procedure ConfigProfiler;
begin
{$IF CompilerVersion >= 34}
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

procedure ConfigDatabase;
var
  lParams: TStringList;
begin
  lParams := TStringList.Create;
  try
    lParams.Add('DriverID=PG');
    lParams.Add('Server=' + dotEnv.Env('db.server', 'localhost'));
    lParams.Add('Port=' + dotEnv.Env('db.port', '5432'));
    lParams.Add('Database=' +
      dotEnv.Env('db.database', 'municipal_library'));
    lParams.Add('User_Name=' + dotEnv.Env('db.username', 'postgres'));
    lParams.Add('Password=' + dotEnv.Env('db.password', 'postgres'));
    lParams.Add('GUIDEndian=Big');
    lParams.Add('Pooled=True');
    lParams.Add('POOL_MaximumItems=50');
    FDManager.AddConnectionDef(CON_DEF_NAME, 'PG', lParams);
  finally
    lParams.Free;
  end;
end;

procedure MigrateSchema;
var
  lConn: TFDConnection;
begin
  lConn := TFDConnection.Create(nil);
  try
    lConn.ConnectionDefName := CON_DEF_NAME;
    lConn.Open;
    lConn.ExecSQL(
      'ALTER TABLE books ADD COLUMN IF NOT EXISTS ' +
      'objversion integer NOT NULL DEFAULT 0');
    lConn.ExecSQL(
      'ALTER TABLE books ADD COLUMN IF NOT EXISTS ' +
      'created_at timestamptz NOT NULL DEFAULT now()');
    lConn.ExecSQL(
      'ALTER TABLE books ADD COLUMN IF NOT EXISTS ' +
      'title_upper varchar(100) ' +
      'GENERATED ALWAYS AS (upper(title)) STORED');
    lConn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS book_tags (' +
      '  book_id integer NOT NULL REFERENCES books(id) ' +
      '    ON DELETE CASCADE,' +
      '  tag varchar(30) NOT NULL,' +
      '  assigned_by varchar(50) NOT NULL DEFAULT ''catalog'',' +
      '  PRIMARY KEY (book_id, tag))');
    lConn.ExecSQL(
      'INSERT INTO book_tags (book_id, tag, assigned_by) VALUES ' +
      '  (7, ''tragedy'', ''daniele''),' +
      '  (7, ''theatre'', ''daniele''),' +
      '  (12, ''adventure'', ''bruce''),' +
      '  (15, ''poetry'', ''daniele''),' +
      '  (15, ''medieval'', ''peter'')' +
      ' ON CONFLICT DO NOTHING');
    LogI('Schema migration applied: books extended with ' +
      'objversion, created_at, title_upper; book_tags created');
  finally
    lConn.Free;
  end;
end;

procedure Boot;
begin
  ConfigDotEnv;
  ConfigLogger;
  ConfigProfiler;
  ConfigDatabase;
  MigrateSchema;
end;

end.
