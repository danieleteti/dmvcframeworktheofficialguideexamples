// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit SampleEntitiesU;

interface

uses
  MVCFramework.Serializer.Commons;

type
  [MVCNameCase(ncCamelCase)]
  TPerson = class
  private
    fID: Integer;
    fFirstName: String;
    fLastName: String;
  public
    property ID: Integer read fID write fID;
    property FirstName: String read fFirstName write fFirstName;
    property LastName: String read fLastName write fLastName;
    constructor Create(const AID: Integer;
      const AFirstName, ALastName: String); overload;
    constructor Create; overload;
  end;

  [MVCNameCase(ncCamelCase)]
  TPersonSearch = class
  private
    fLastName: String;
  public
    property LastName: String read fLastName write fLastName;
  end;

implementation

constructor TPerson.Create(const AID: Integer;
  const AFirstName, ALastName: String);
begin
  inherited Create;
  fID := AID;
  fFirstName := AFirstName;
  fLastName := ALastName;
end;

constructor TPerson.Create;
begin
  inherited Create;
end;

end.
