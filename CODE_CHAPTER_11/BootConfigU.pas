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

// Startup configuration: dotEnv, LoggerPro, DMVC profiler and the FireDAC
// PostgreSQL connection definition used by MVCActiveRecord.
// Call Boot once, before any LogI/LogW/LogE call.

interface

procedure Boot;

const
  // The FireDAC connection-definition name the ActiveRecord middleware
  // hands out to every request.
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

{ --- private ---------------------------------------------------------------- }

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
        dotEnv.Env('logger.file.basename', 'Ch11ActiveRecordDepth'))
      .WithMaxFileSizeInKB(dotEnv.Env('logger.file.max_kb', 10000))
      .WithMaxBackupFiles(dotEnv.Env('logger.file.max_backups', 5))
      .Done
    ;
  SetDefaultLogger(lBuilder.Build);
end;

procedure ConfigProfiler;
begin
{$IF CompilerVersion >= 34} //SYDNEY+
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
    // PostgreSQL/FireDAC GUID byte order (see RSP-19755).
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
  // Same self-provisioning approach as Chapter 9: every statement is
  // idempotent, so pointing the project at a clean municipal_library is all
  // the setup there is. What this chapter needs on top of the canonical
  // schema is the operational tier: audit columns, a soft-delete sentinel
  // and one table holding two kinds of row.
  lConn := TFDConnection.Create(nil);
  try
    lConn.ConnectionDefName := CON_DEF_NAME;
    lConn.Open;

    // Chapter 9 already extends books; repeated here so this project runs
    // on its own, against a database Chapter 9 never touched.
    lConn.ExecSQL('ALTER TABLE books ADD COLUMN IF NOT EXISTS ' +
      'objversion integer NOT NULL DEFAULT 0');
    lConn.ExecSQL('ALTER TABLE books ADD COLUMN IF NOT EXISTS ' +
      'created_at timestamptz NOT NULL DEFAULT now()');
    lConn.ExecSQL('ALTER TABLE books ADD COLUMN IF NOT EXISTS ' +
      'title_upper varchar(100) GENERATED ALWAYS AS (upper(title)) STORED');

    // The audit tier on customers. created_at and updated_at are NOT NULL
    // with a default so rows that predate this migration get a value;
    // created_by and updated_by stay nullable, because for those rows there
    // is no honest answer.
    lConn.ExecSQL('ALTER TABLE customers ADD COLUMN IF NOT EXISTS ' +
      'email varchar(120)');
    lConn.ExecSQL('ALTER TABLE customers ADD COLUMN IF NOT EXISTS ' +
      'created_at timestamptz NOT NULL DEFAULT now()');
    lConn.ExecSQL('ALTER TABLE customers ADD COLUMN IF NOT EXISTS ' +
      'updated_at timestamptz NOT NULL DEFAULT now()');
    lConn.ExecSQL('ALTER TABLE customers ADD COLUMN IF NOT EXISTS ' +
      'created_by varchar(50)');
    lConn.ExecSQL('ALTER TABLE customers ADD COLUMN IF NOT EXISTS ' +
      'updated_by varchar(50)');
    // The soft-delete sentinel. Nullable by definition: NULL means alive.
    lConn.ExecSQL('ALTER TABLE customers ADD COLUMN IF NOT EXISTS ' +
      'deleted_at timestamptz');

    // notices: one table, two kinds of notice, told apart by notice_kind.
    // The kind-specific columns are nullable because a reservation notice
    // has no days_late and an overdue notice has no hold_until.
    lConn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS notices (' +
      '  id integer GENERATED BY DEFAULT AS IDENTITY,' +
      '  notice_kind varchar(20) NOT NULL,' +
      '  customer_id integer NOT NULL REFERENCES customers(id),' +
      '  sent_on date NOT NULL DEFAULT current_date,' +
      '  body text,' +
      '  days_late integer,' +
      '  hold_until date,' +
      '  CONSTRAINT notices_pkey PRIMARY KEY (id))');

    // Subject tags, from Chapter 9, for the atomic upsert.
    lConn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS book_tags (' +
      '  book_id integer NOT NULL REFERENCES books(id) ' +
      '    ON DELETE CASCADE,' +
      '  tag varchar(30) NOT NULL,' +
      '  assigned_by varchar(50) NOT NULL DEFAULT ''catalog'',' +
      '  PRIMARY KEY (book_id, tag))');

    LogI('Schema migration applied: customers extended with email, ' +
      'audit columns and deleted_at; notices and book_tags created');
  finally
    lConn.Free;
  end;
end;

{ --- public ----------------------------------------------------------------- }

procedure Boot;
begin
  ConfigDotEnv;
  ConfigLogger;
  ConfigProfiler;
  ConfigDatabase;
  MigrateSchema;
end;

end.
