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
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.JSONRPC,
  EntitiesU;

type
  // This plain class is published as a JSON-RPC endpoint. Every public
  // method becomes a callable RPC method. No controller, no routing
  // attributes: the method name IS the RPC method name.
  THeroesRPC = class
  public
    // A classic request: scalar params in, scalar result out.
    [MVCDoc('Returns Value1 minus Value2')]
    function Subtract(Value1, Value2: Integer): Integer;

    // Returns a TObject descendant. The framework serializes it as a
    // JSON object placed in the response "result" member.
    [MVCDoc('Returns a hero by alias')]
    function GetHero(const aAlias: String): THero;

    // A method exposed over GET as well as POST.
    [MVCJSONRPCAllowGET]
    [MVCDoc('Reverses the input string')]
    function ReverseString(const aText: String): String;

    // A fire-and-forget method, called as a notification (no id).
    [MVCDoc('Server-side side effect, no result expected')]
    procedure RegisterVisit(const aWho: String);

    // Demonstrates error mapping: raising EMVCJSONRPCError turns into
    // a JSON-RPC error object with a custom code and message.
    [MVCDoc('Always raises a JSON-RPC error')]
    function Divide(Dividend, Divisor: Integer): Integer;
  end;

implementation

uses
  System.SysUtils,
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
  // Notifications produce no response, so we just log the side effect.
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

end.
