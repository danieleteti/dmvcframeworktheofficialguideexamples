// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit EntitiesU;

interface

type
  THero = class
  private
    fID: Integer;
    fAlias: String;
    fRealName: String;
    fTeam: String;
    fActive: Boolean;
  public
    property ID: Integer read fID write fID;
    property Alias: String read fAlias write fAlias;
    property RealName: String read fRealName write fRealName;
    property Team: String read fTeam write fTeam;
    property Active: Boolean read fActive write fActive;
    constructor Create(ID: Integer; const Alias, RealName,
      Team: String; Active: Boolean);
  end;

implementation

constructor THero.Create(ID: Integer; const Alias, RealName,
  Team: String; Active: Boolean);
begin
  inherited Create;
  fID := ID;
  fAlias := Alias;
  fRealName := RealName;
  fTeam := Team;
  fActive := Active;
end;

end.
