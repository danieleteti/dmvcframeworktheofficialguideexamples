// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit JsonRpcU;

interface

uses
  System.SysUtils,
  JsonDataObjects,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.JSONRPC,
  EntitiesU;

type
  EHeroNotFound = class(Exception);

  THeroesRPC = class
  public
    [MVCDoc('Returns Value1 minus Value2')]
    function Subtract(Value1, Value2: Integer): Integer;

    [MVCDoc('Returns a hero by alias')]
    function GetHero(const aAlias: String): THero;

    [MVCJSONRPCAllowGET]
    [MVCDoc('Reverses the input string')]
    function ReverseString(const aText: String): String;

    [MVCDoc('Server-side side effect, no result expected')]
    procedure RegisterVisit(const aWho: String);

    [MVCDoc('Always raises a JSON-RPC error')]
    function Divide(Dividend, Divisor: Integer): Integer;

    [MVCDoc('Returns the real name behind an alias')]
    function GetSecretIdentity(const aAlias: String): String;

    [MVCDoc('Reads the appearances from the archive')]
    function GetArchivedAppearances(const aAlias: String): Integer;

    procedure OnBeforeParseHook(const Context: TWebContext;
      const JSON: TJsonObject);
    procedure OnBeforeCallHook(const Context: TWebContext;
      const JSON: TJsonObject);
  end;

implementation

uses
  System.StrUtils,
  MVCFramework.Logger;

function THeroesRPC.Subtract(Value1, Value2: Integer): Integer;
begin
  Result := Value1 - Value2;
end;

function THeroesRPC.GetHero(const aAlias: String): THero;
begin
  if SameText(aAlias, 'Hulk') then
    Result := THero.Create('Hulk', 'Bruce Banner', 1)
  else if SameText(aAlias, 'Spider-Man') then
    Result := THero.Create('Spider-Man', 'Peter Parker', 1)
  else
    Result := THero.Create(aAlias, 'Unknown', 0);
end;

function THeroesRPC.ReverseString(const aText: String): String;
begin
  Result := System.StrUtils.ReverseString(aText);
end;

procedure THeroesRPC.RegisterVisit(const aWho: String);
begin
  LogI('Visit registered for: ' + aWho);
end;

function THeroesRPC.Divide(Dividend, Divisor: Integer): Integer;
begin
  if Divisor = 0 then
    raise EMVCJSONRPCError.Create(
      JSONRPC_USER_ERROR + 1,
      'Cannot divide by zero');
  Result := Dividend div Divisor;
end;

function THeroesRPC.GetSecretIdentity(const aAlias: String): String;
begin
  if SameText(aAlias, 'Hulk') then
    Exit('Bruce Banner');
  raise EHeroNotFound.CreateFmt('No hero with alias "%s"', [aAlias]);
end;

function THeroesRPC.GetArchivedAppearances(
  const aAlias: String): Integer;
begin
  raise Exception.Create('[FireDAC][Phys][PG] could not connect ' +
    'to server "archive-db.internal:5432" as user "heroes_rw"');
end;

procedure THeroesRPC.OnBeforeParseHook(const Context: TWebContext;
  const JSON: TJsonObject);
begin
  if not Context.Request.Headers['Origin'].IsEmpty then
    raise EMVCJSONRPCError.Create(JSONRPC_USER_ERROR + 4,
      'Browser requests are not accepted');
end;

procedure THeroesRPC.OnBeforeCallHook(const Context: TWebContext;
  const JSON: TJsonObject);
begin
  if SameText(JSON.S['method'], 'GetSecretIdentity') and
    (not Context.LoggedUser.IsValid) then
    raise EMVCJSONRPCError.Create(JSONRPC_USER_ERROR + 3,
      'Login required');
end;

end.
