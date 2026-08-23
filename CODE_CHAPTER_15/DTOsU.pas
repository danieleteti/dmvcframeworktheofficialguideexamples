// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit DTOsU;

// A master-detail Data Transfer Object: a single checkout for one
// customer, carrying the list of lendings to open in one request.

interface

uses
  System.Generics.Collections,
  MVCFramework.Validators, // MVCRequired
  MVCFramework.Serializer.Commons, // MVCListOf, MVCNameCase
  MVCFramework.Nullables,
  EntitiesU;

type
  [MVCNameCase(ncCamelCase)]
  TCheckout = class
  private
    [MVCRequired]
    fCustomerID: Integer;
    [MVCRequired]
    [MVCListOf(TLending)]
    fLendings: TObjectList<TLending>;
  public
    constructor Create;
    destructor Destroy; override;
    property CustomerID: Integer
      read fCustomerID write fCustomerID;
    property Lendings: TObjectList<TLending>
      read fLendings write fLendings;
  end;

implementation

{ TCheckout }

constructor TCheckout.Create;
begin
  inherited Create;
  fLendings := TObjectList<TLending>.Create(True);
end;

destructor TCheckout.Destroy;
begin
  fLendings.Free;
  inherited;
end;

end.
