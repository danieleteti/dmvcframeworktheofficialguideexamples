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

function MakeSalt: TBytes;
function HashPassword(const Password: string;
  const Salt: TBytes): TBytes;

function Users: TUserStore;

implementation

uses
  System.NetEncoding,
  MVCFramework.Crypt.Utils;

const
  PBKDF2_ITERATIONS = 100000;
  PBKDF2_KEYLEN_BYTES = 32;

function MakeSalt: TBytes;
begin
  Result := RandomBytes(16);
end;

function HashPassword(const Password: string;
  const Salt: TBytes): TBytes;
begin
  Result := PBKDF2(
    TEncoding.UTF8.GetBytes(Password),
    Salt,
    PBKDF2_ITERATIONS,
    PBKDF2_KEYLEN_BYTES,
    pbhSHA256);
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
      Result := False;
end;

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
