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

interface

uses
  System.Generics.Collections,
  MVCFramework.Validators,
  MVCFramework.Serializer.Commons,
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
