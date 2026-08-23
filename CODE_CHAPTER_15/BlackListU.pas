// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit BlackListU;

// A JWT is stateless: once issued it stays valid until it expires.
// To support an immediate logout we keep a server-side blacklist of
// revoked tokens. The blacklist middleware calls OnNewJWTToBlackList
// on /logout (we store the token) and OnAcceptToken on every other
// request (we reject the token if it has been revoked). In production
// this set would live in Redis with a TTL equal to the token's
// remaining lifetime; here a thread-safe in-memory set is enough.

interface

uses
  MVCFramework;

// Stores a token so it can no longer be used (logout/revocation).
procedure RevokeToken(AContext: TWebContext; AJWTToken: string);

// Accepts a token unless it has been revoked.
procedure AcceptToken(AContext: TWebContext; AJWTToken: string;
  var AAccepted: Boolean);

implementation

uses
  System.SysUtils,
  System.Classes,
  System.SyncObjs,
  System.Generics.Collections,
  MVCFramework.Logger;

var
  gRevoked: TDictionary<string, Boolean>;
  gLock: TCriticalSection;

procedure RevokeToken(AContext: TWebContext; AJWTToken: string);
begin
  gLock.Enter;
  try
    gRevoked.AddOrSetValue(AJWTToken, True);
  finally
    gLock.Leave;
  end;
  LogI('AUTH token revoked (logout)');
end;

procedure AcceptToken(AContext: TWebContext; AJWTToken: string;
  var AAccepted: Boolean);
begin
  gLock.Enter;
  try
    AAccepted := not gRevoked.ContainsKey(AJWTToken);
  finally
    gLock.Leave;
  end;
end;

initialization

gRevoked := TDictionary<string, Boolean>.Create;
gLock := TCriticalSection.Create;

finalization

gRevoked.Free;
gLock.Free;

end.
