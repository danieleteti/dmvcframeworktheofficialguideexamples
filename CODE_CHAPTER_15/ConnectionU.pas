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

// Defines the FireDAC connection definition the ActiveRecord
// middleware will hand to every request. The definition is created
// once, programmatically, so no external FDConnectionDefs.ini is
// needed.

interface

const
  CON_DEF_NAME = 'municipal_library';

procedure CreatePostgresConnectionDef;

implementation

uses
  System.Classes,
  MVCFramework.Commons,
  FireDAC.Comp.Client,
  FireDAC.Phys.PG,    // links the PostgreSQL FireDAC driver
  FireDAC.Phys.PGDef;

procedure CreatePostgresConnectionDef;
var
  lParams: TStringList;
begin
  lParams := TStringList.Create;
  try
    lParams.Add('DriverID=PG');
    lParams.Add('Server=' +
      dotEnv.Env('db.server', 'localhost'));
    lParams.Add('Port=' +
      dotEnv.Env('db.port', '5432'));
    lParams.Add('Database=' +
      dotEnv.Env('db.database', 'municipal_library'));
    lParams.Add('User_Name=' +
      dotEnv.Env('db.username', 'postgres'));
    lParams.Add('Password=' +
      dotEnv.Env('db.password', 'postgres'));
    // PostgreSQL stores GUIDs big-endian (RSP-19755)
    lParams.Add('GUIDEndian=Big');
    lParams.Add('Pooled=True');
    lParams.Add('POOL_MaximumItems=50');
    FDManager.AddConnectionDef(CON_DEF_NAME, 'PG', lParams);
  finally
    lParams.Free;
  end;
end;

end.
