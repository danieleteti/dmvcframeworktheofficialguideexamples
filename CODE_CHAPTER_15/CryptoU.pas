// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit CryptoU;

interface

const
  PASSWORD_ITERATIONS = 100000;
  PASSWORD_KEY_SIZE = 40;

function NewSalt: string;

function HashPassword(const APassword, ASalt: string;
  const AIterations: Integer): string;

implementation

uses
  System.SysUtils,
  MVCFramework.Commons,
  MVCFramework.Crypt.Utils;

function NewSalt: string;
begin
  Result := TGUID.NewGuid.ToString;
end;

function HashPassword(const APassword, ASalt: string;
  const AIterations: Integer): string;
var
  lPwdBytes: TBytes;
  lSaltBytes: TBytes;
  lDerived: TBytes;
begin
  lPwdBytes := TEncoding.UTF8.GetBytes(APassword);
  lSaltBytes := TEncoding.UTF8.GetBytes(ASalt);
  lDerived := PBKDF2(lPwdBytes, lSaltBytes, AIterations,
    PASSWORD_KEY_SIZE, pbhSHA256);
  Result := BytesToHex(lDerived);
end;

end.
