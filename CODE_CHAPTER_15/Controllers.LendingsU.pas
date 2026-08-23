// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.LendingsU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  System.Generics.Collections,
  EntitiesU,
  DTOsU;

type
  [MVCPath('/api/lendings')]
  TLendingsController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetLendings: TObjectList<TLending>;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetLendingByID(const ID: Integer): TLending;

    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    function CreateLending(
      [MVCFromBody] const Lending: TLending): IMVCResponse;

    // Master-detail: one customer, many lendings, one transaction.
    [MVCPath('/checkout')]
    [MVCHTTPMethod([httpPOST])]
    function Checkout(
      [MVCFromBody] const ACheckout: TCheckout): IMVCResponse;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpDELETE])]
    function DeleteLendingByID(const ID: Integer): IMVCResponse;
  end;

implementation

uses
  System.SysUtils,
  MVCFramework.Logger,
  MVCFramework.ActiveRecord;

function TLendingsController.GetLendings: TObjectList<TLending>;
begin
  Result := TMVCActiveRecord.SelectRQL<TLending>(
    'sort(+lendingStart)', 100);
end;

function TLendingsController.GetLendingByID(
  const ID: Integer): TLending;
begin
  Result := TMVCActiveRecord.GetByPK<TLending>(ID, False);
  if Result = nil then
  begin
    raise EMVCException.Create(HTTP_STATUS.NotFound,
      'Lending not found');
  end;
end;

function TLendingsController.CreateLending(
  [MVCFromBody] const Lending: TLending): IMVCResponse;
begin
  Lending.Insert;
  Result := CreatedResponse('/api/lendings/' +
    Lending.ID.ToString, 'Lending created');
end;

function TLendingsController.Checkout(
  [MVCFromBody] const ACheckout: TCheckout): IMVCResponse;
var
  lLending: TLending;
begin
  if ACheckout.Lendings.Count = 0 then
  begin
    raise EMVCException.Create(HTTP_STATUS.UnprocessableEntity,
      'A checkout must contain at least one lending');
  end;
  // The whole checkout succeeds or fails as a single unit.
  var lTx := TMVCActiveRecord.UseTransactionContext;
  for lLending in ACheckout.Lendings do
  begin
    lLending.CustomerID := ACheckout.CustomerID;
    lLending.Insert;
  end;
  LogI(Format('Checkout for customer %d: %d lendings',
    [ACheckout.CustomerID, ACheckout.Lendings.Count]));
  Result := CreatedResponse('/api/customers/' +
    ACheckout.CustomerID.ToString + '/lendings',
    Format('%d lendings created', [ACheckout.Lendings.Count]));
end;

function TLendingsController.DeleteLendingByID(
  const ID: Integer): IMVCResponse;
var
  lLending: TLending;
begin
  lLending := TMVCActiveRecord.GetByPK<TLending>(ID, False);
  if lLending = nil then
  begin
    raise EMVCException.Create(HTTP_STATUS.NotFound,
      'Lending not found');
  end;
  try
    lLending.Delete;
  finally
    lLending.Free;
  end;
  Result := NoContentResponse;
end;

end.
