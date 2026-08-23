// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit LoggerSinksU;

// A custom LoggerPro appender that persists every log row to a SQLite
// table via FireDAC. LoggerPro runs each appender on its own dedicated
// background thread, so this appender owns a single FireDAC connection
// for its lifetime: Setup opens it, WriteLog inserts, TearDown closes it.

interface

uses
  System.SysUtils,
  System.Classes,
  LoggerPro,
  FireDAC.Comp.Client,
  FireDAC.Stan.Def,
  FireDAC.Stan.Async,
  FireDAC.Stan.Param,
  FireDAC.DApt,
  FireDAC.Phys.SQLite;

type
  TLoggerProSQLiteAppender = class(TLoggerProAppenderBase)
  private
    FDatabaseFile: string;
    FConnection: TFDConnection;
    FInsert: TFDQuery;
    procedure EnsureSchema;
  public
    constructor Create(const ADatabaseFile: string); reintroduce;
    procedure Setup; override;
    procedure TearDown; override;
    procedure WriteLog(const aLogItem: TLogItem); override;
  end;

implementation

{ TLoggerProSQLiteAppender }

constructor TLoggerProSQLiteAppender.Create(const ADatabaseFile: string);
begin
  inherited Create;
  FDatabaseFile := ADatabaseFile;
end;

procedure TLoggerProSQLiteAppender.EnsureSchema;
begin
  FConnection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS app_log (' +
    '  id INTEGER PRIMARY KEY AUTOINCREMENT,' +
    '  ts TEXT NOT NULL,' +
    '  level TEXT NOT NULL,' +
    '  tag TEXT,' +
    '  message TEXT NOT NULL,' +
    '  thread_id INTEGER)');
end;

procedure TLoggerProSQLiteAppender.Setup;
begin
  inherited;
  FConnection := TFDConnection.Create(nil);
  FConnection.DriverName := 'SQLite';
  FConnection.Params.Values['Database'] := FDatabaseFile;
  FConnection.Params.Values['LockingMode'] := 'Normal';
  FConnection.LoginPrompt := False;
  FConnection.Open;
  EnsureSchema;

  FInsert := TFDQuery.Create(nil);
  FInsert.Connection := FConnection;
  FInsert.SQL.Text :=
    'INSERT INTO app_log (ts, level, tag, message, thread_id) ' +
    'VALUES (:ts, :level, :tag, :message, :thread_id)';
end;

procedure TLoggerProSQLiteAppender.TearDown;
begin
  FInsert.Free;
  FConnection.Free;
  inherited;
end;

procedure TLoggerProSQLiteAppender.WriteLog(const aLogItem: TLogItem);
begin
  FInsert.ParamByName('ts').AsString :=
    FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', aLogItem.TimeStamp);
  FInsert.ParamByName('level').AsString := aLogItem.LogTypeAsString;
  FInsert.ParamByName('tag').AsString := aLogItem.LogTag;
  FInsert.ParamByName('message').AsString := aLogItem.LogMessage;
  FInsert.ParamByName('thread_id').AsLargeInt := aLogItem.ThreadID;
  FInsert.ExecSQL;
end;

end.
