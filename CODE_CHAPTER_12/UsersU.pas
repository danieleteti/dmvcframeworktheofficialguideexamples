// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit UsersU;

// A tiny in-memory user store for the Authentication & Authorization
// chapter. Passwords are NEVER kept in clear text: each record holds a
// random salt and the PBKDF2 hash of the password. No database needed.

interface

uses
  System.SysUtils,
  System.Generics.Collections;

type
  TAppUser = record
    UserName: string;
    Salt: TBytes;
    PasswordHash: TBytes;
    Roles: TArray<string>;
  end;

  TUserStore = class
  private
    fUsers: TDictionary<string, TAppUser>;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AddUser(const UserName, Password: string;
      const Roles: TArray<string>);
    function TryAuthenticate(const UserName, Password: string;
      out Roles: TArray<string>): Boolean;
  end;

// PBKDF2 helpers built on the framework's MVCFramework.Crypt.Utils.
function MakeSalt: TBytes;
function HashPassword(const Password: string;
  const Salt: TBytes): TBytes;

// Process-wide store, seeded with the Marvel cast at startup.
function Users: TUserStore;

implementation

uses
  System.NetEncoding,
  IdHMACSHA1,
  MVCFramework.Crypt.Utils;

const
  PBKDF2_ITERATIONS = 100000;
  PBKDF2_KEYLEN_BYTES = 32;

function MakeSalt: TBytes;
var
  I: Integer;
begin
  SetLength(Result, 16);
  for I := 0 to High(Result) do
    Result[I] := Byte(Random(256));
end;

function HashPassword(const Password: string;
  const Salt: TBytes): TBytes;
begin
  // PBKDF2-HMAC-SHA1: salt + stretch the password 100,000 times.
  Result := PBKDF2(
    TEncoding.UTF8.GetBytes(Password),
    Salt,
    PBKDF2_ITERATIONS,
    PBKDF2_KEYLEN_BYTES,
    TIdHMACSHA1);
end;

function SameBytes(const A, B: TBytes): Boolean;
var
  I: Integer;
begin
  if Length(A) <> Length(B) then
    Exit(False);
  Result := True;
  for I := 0 to High(A) do
    if A[I] <> B[I] then
      Result := False; // constant-time-ish: no early exit
end;

{ TUserStore }

constructor TUserStore.Create;
begin
  inherited Create;
  fUsers := TDictionary<string, TAppUser>.Create;
end;

destructor TUserStore.Destroy;
begin
  fUsers.Free;
  inherited;
end;

procedure TUserStore.AddUser(const UserName, Password: string;
  const Roles: TArray<string>);
var
  lUser: TAppUser;
begin
  lUser.UserName := UserName;
  lUser.Salt := MakeSalt;
  lUser.PasswordHash := HashPassword(Password, lUser.Salt);
  lUser.Roles := Roles;
  fUsers.AddOrSetValue(UserName, lUser);
end;

function TUserStore.TryAuthenticate(const UserName, Password: string;
  out Roles: TArray<string>): Boolean;
var
  lUser: TAppUser;
  lCandidate: TBytes;
begin
  Roles := [];
  if not fUsers.TryGetValue(UserName, lUser) then
    Exit(False);
  lCandidate := HashPassword(Password, lUser.Salt);
  Result := SameBytes(lCandidate, lUser.PasswordHash);
  if Result then
    Roles := lUser.Roles;
end;

var
  gUsers: TUserStore = nil;

function Users: TUserStore;
begin
  if gUsers = nil then
  begin
    gUsers := TUserStore.Create;
    // Marvel cast. In a real system this comes from a database.
    gUsers.AddUser('bruce', 'banner-secret', ['admin', 'user']);
    gUsers.AddUser('peter', 'parker-secret', ['user']);
    gUsers.AddUser('scott', 'lang-secret', ['user']);
  end;
  Result := gUsers;
end;

initialization

finalization
  gUsers.Free;

end.
