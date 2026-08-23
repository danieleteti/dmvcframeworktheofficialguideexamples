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

uses
  MVCFramework.Serializer.Commons;

type
  [MVCNameCase(ncLowerCase)]
  THero = class
  private
    FID: Integer;
    FName: String;
    FAlias: String;
    FCity: String;
  public
    property ID: Integer read FID write FID;
    property Name: String read FName write FName;
    property Alias: String read FAlias write FAlias;
    property City: String read FCity write FCity;
    constructor Create(
      const AID: Integer;
      const AName, AAlias, ACity: String); overload;
    constructor Create; overload;
  end;

implementation

constructor THero.Create(
  const AID: Integer;
  const AName, AAlias, ACity: String);
begin
  inherited Create;
  FID := AID;
  FName := AName;
  FAlias := AAlias;
  FCity := ACity;
end;

constructor THero.Create;
begin
  inherited Create;
end;

end.
