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

interface

uses
  FireDAC.Comp.Client;

const
  CON_DEF_NAME = 'municipal_library';

function CreateLibraryConnection: TFDConnection;

function NewLibraryQuery: TFDQuery;

implementation

uses
  System.SysUtils,
  System.Classes,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Def,
  FireDAC.Stan.Async,
  FireDAC.DApt,
  FireDAC.Phys,
  FireDAC.Phys.PG,
  FireDAC.Phys.PGDef,
  FireDAC.ConsoleUI.Wait,
  MVCFramework.Commons;

procedure RegisterConnectionDefinition;
var
  LParams: TStringList;
begin
  LParams := TStringList.Create;
  try
    LParams.Add('DriverID=PG');
    LParams.Add('Server=' + dotEnv.Env('db.server', 'localhost'));
    LParams.Add('Port=' + dotEnv.Env('db.port', '5432'));
    LParams.Add('Database=' +
      dotEnv.Env('db.database', 'municipal_library'));
    LParams.Add('User_Name=' + dotEnv.Env('db.username', 'postgres'));
    LParams.Add('Password=' + dotEnv.Env('db.password', 'postgres'));
    LParams.Add('Pooled=True');
    FDManager.AddConnectionDef(CON_DEF_NAME, 'PG', LParams);
  finally
    LParams.Free;
  end;
end;

var
  gDefRegistered: Boolean = False;

function CreateLibraryConnection: TFDConnection;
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

function NewLibraryQuery: TFDQuery;
var
  lConn: TFDConnection;
begin
  Result := TFDQuery.Create(nil);
  try
    lConn := CreateLibraryConnection;
    Result.InsertComponent(lConn);
    Result.Connection := lConn;
  except
    Result.Free;
    raise;
  end;
end;

end.
