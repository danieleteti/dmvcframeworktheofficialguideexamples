// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit StaffAuthU;

interface

uses
  MVCFramework.Filters;

const
  ROLE_LIBRARIAN = 'librarian';
  ROLE_VOLUNTEER = 'volunteer';

type
  TStaffToken = record
    UserName: string;
    Token: string;
    Role: string;
    class function Create(const AUserName, AToken, ARole: string): TStaffToken; static;
  end;

function StaffTokens(const AStaff: TArray<TStaffToken>): TMVCBearerValidator;

implementation

uses
  System.SysUtils,
  System.Generics.Collections;

class function TStaffToken.Create(const AUserName, AToken,
  ARole: string): TStaffToken;
begin
  Result.UserName := AUserName;
  Result.Token := AToken;
  Result.Role := ARole;
end;

function StaffTokens(const AStaff: TArray<TStaffToken>): TMVCBearerValidator;
var
  lStaff: TArray<TStaffToken>;
  lPairs: TArray<TPair<string, string>>;
  lCheck: TMVCBearerValidator;
  I: Integer;
begin
  lStaff := Copy(AStaff);
  SetLength(lPairs, Length(lStaff));
  for I := 0 to High(lStaff) do
    lPairs[I] := TPair<string, string>.Create(lStaff[I].UserName, lStaff[I].Token);
  lCheck := StaticBearerTokens(lPairs);
  Result :=
    function(const AToken: string; out AUserName: string;
      var ARoles: TArray<string>): Boolean
    var
      lMember: TStaffToken;
    begin
      Result := lCheck(AToken, AUserName, ARoles);
      if Result then
        for lMember in lStaff do
          if lMember.UserName = AUserName then
            ARoles := [lMember.Role];
    end;
end;

end.
