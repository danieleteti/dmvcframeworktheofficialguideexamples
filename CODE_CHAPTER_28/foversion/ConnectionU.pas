// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit ConnectionU;

// Self-contained SQLite bootstrap for the foVersion demo. We create a
// throwaway database file in the executable folder, build the customers
// table (with an objversion column), and seed a single row so the
// chapter's curl walkthrough always starts from a known state.

interface

uses
  FireDAC.Comp.Client;

const
  CON_DEF_NAME = 'foversion';

function CreateConnection: TFDConnection;
procedure BootstrapDatabase;

implementation

uses
  System.SysUtils,
  System.IOUtils,
  System.Classes,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Def,
  FireDAC.Stan.Async,
  FireDAC.DApt,
  FireDAC.Phys,
  FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteDef,
  FireDAC.ConsoleUI.Wait,
  MVCFramework.Commons,
  MVCFramework.ActiveRecord;

var
  gDefRegistered: Boolean = False;

function DBPath: string;
begin
  Result := TPath.Combine(AppPath, 'foversion.db');
end;

procedure RegisterConnectionDefinition;
var
  LParams: TStringList;
begin
  LParams := TStringList.Create;
  try
    LParams.Add('DriverID=SQLite');
    LParams.Add('Database=' + DBPath);
    LParams.Add('LockingMode=Normal');
    FDManager.AddConnectionDef(CON_DEF_NAME, 'SQLite', LParams);
  finally
    LParams.Free;
  end;
end;

function CreateConnection: TFDConnection;
begin
  if not gDefRegistered then
  begin
    RegisterConnectionDefinition;
    gDefRegistered := True;
  end;
  Result := TFDConnection.Create(nil);
  try
    Result.ConnectionDefName := CON_DEF_NAME;
    Result.Open;
  except
    Result.Free;
    raise;
  end;
end;

procedure BootstrapDatabase;
var
  lConn: TFDConnection;
begin
  if TFile.Exists(DBPath) then
    TFile.Delete(DBPath);
  lConn := CreateConnection;
  try
    lConn.ExecSQL(
      'CREATE TABLE customers (' +
      ' id INTEGER PRIMARY KEY AUTOINCREMENT,' +
      ' code VARCHAR(20),' +
      ' description VARCHAR(200),' +
      ' rating INTEGER,' +
      ' objversion INTEGER NOT NULL DEFAULT 1)');
    lConn.ExecSQL(
      'INSERT INTO customers' +
      ' (code, description, rating, objversion)' +
      ' VALUES (''C001'', ''bit Time Professionals'', 5, 1)');
  finally
    lConn.Free;
  end;
end;

end.
