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

// Local SQLite setup for the chapter. The database file lives
// next to the executable; on first run we create the schema and
// seed a few products, so the project is self-contained.

interface

const
  CON_DEF_NAME = 'RepositoryDemoCon';

procedure CreateSQLiteConnectionDef;
procedure EnsureDatabase;

implementation

uses
  System.SysUtils,
  System.IOUtils,
  System.Classes,
  FireDAC.Comp.Client,
  FireDAC.Stan.Intf,
  FireDAC.Phys,
  FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteDef,
  FireDAC.Stan.Def,
  FireDAC.DApt;

function DatabaseFileName: string;
begin
  Result := TPath.Combine(
    TPath.GetDirectoryName(ParamStr(0)),
    'repository_demo.db');
end;

procedure CreateSQLiteConnectionDef;
var
  lParams: TStringList;
begin
  lParams := TStringList.Create;
  try
    lParams.Add('Database=' + DatabaseFileName);
    lParams.Add('StringFormat=Unicode');
    lParams.Add('LockingMode=Normal');
    lParams.Add('Pooled=True');
    lParams.Add('POOL_MaximumItems=10');
    FDManager.AddConnectionDef(CON_DEF_NAME, 'SQLite', lParams);
  finally
    lParams.Free;
  end;
end;

procedure EnsureDatabase;
var
  lConn: TFDConnection;
begin
  if TFile.Exists(DatabaseFileName) then
    Exit;

  lConn := TFDConnection.Create(nil);
  try
    lConn.ConnectionDefName := CON_DEF_NAME;
    lConn.Open;
    lConn.ExecSQL(
      'CREATE TABLE products (' +
      '  id INTEGER PRIMARY KEY AUTOINCREMENT,' +
      '  description VARCHAR(200) NOT NULL,' +
      '  price NUMERIC(10,2) NOT NULL,' +
      '  stock INTEGER NOT NULL)');
    lConn.ExecSQL(
      'INSERT INTO products (description, price, stock) ' +
      'VALUES (?, ?, ?)',
      ['Vibranium Shield', 1200.00, 3]);
    lConn.ExecSQL(
      'INSERT INTO products (description, price, stock) ' +
      'VALUES (?, ?, ?)',
      ['Arc Reactor', 999.99, 8]);
    lConn.ExecSQL(
      'INSERT INTO products (description, price, stock) ' +
      'VALUES (?, ?, ?)',
      ['Web Shooter', 49.50, 25]);
  finally
    lConn.Free;
  end;
end;

end.
