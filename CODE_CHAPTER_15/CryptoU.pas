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

// Password hashing helpers. Passwords are never stored in clear text:
// we keep a per-user random salt and the PBKDF2/HMAC-SHA256 hash of
// (password + salt), iterated many times. Verifying a password means
// recomputing the same hash and comparing it in constant terms with
// the stored one.

interface

const
  // OWASP-style work factor. The higher it is, the slower an attacker
  // can brute-force a leaked database.
  PASSWORD_ITERATIONS = 100000;
  // Output length of the derived key, in bytes (40 bytes => 80 hex).
  PASSWORD_KEY_SIZE = 40;

// Returns a brand new, unique salt for a freshly created user.
function NewSalt: string;

// Computes the hex-encoded PBKDF2 hash of APassword with ASalt.
function HashPassword(const APassword, ASalt: string;
  const AIterations: Integer): string;

implementation

uses
  System.SysUtils,
  MVCFramework.Commons,        // BytesToHex
  MVCFramework.Crypt.Utils,    // PBKDF2
  IdHMACSHA1;                  // TIdHMACSHA256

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
    PASSWORD_KEY_SIZE, TIdHMACSHA256);
  Result := BytesToHex(lDerived);
end;

end.
