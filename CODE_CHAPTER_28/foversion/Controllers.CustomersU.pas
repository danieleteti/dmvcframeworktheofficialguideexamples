// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.CustomersU;

interface

uses
  MVCFramework,
  MVCFramework.ActiveRecord,
  MVCFramework.Commons,
  EntitiesU;

type
  TUpdateResult = record
    Status: String;
    ObjVersion: Integer;
  end;

  [MVCPath('/api/customers')]
  TCustomersController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetCustomers(
      const [MVCFromQueryString('page', 1)] Page: Integer;
      const [MVCFromQueryString('page_size', 10)] PageSize: Integer)
      : IMVCResponse;

    [MVCPath('/cursorbased')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomersCursorBased(
      const [MVCFromQueryString('cursor', 0)] Cursor: Integer;
      const [MVCFromQueryString('page_size', 10)] PageSize: Integer)
      : IMVCResponse;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomer(const ID: Integer): TCustomer;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    function UpdateCustomer(const ID: Integer;
      const [MVCFromBody] Customer: TCustomer): TUpdateResult;
  end;

implementation

uses
  System.SysUtils,
  System.Math,
  MVCFramework.Serializer.Commons;

const
  MAX_PAGE_SIZE = 20;

function TCustomersController.GetCustomers(const Page: Integer;
  const PageSize: Integer): IMVCResponse;
begin
  var lPage := Max(Page, 1);
  var lPageSize := Min(PageSize, MAX_PAGE_SIZE);
  var lRQL := Format('sort(+id);limit(%d,%d)',
    [(lPage - 1) * lPageSize, lPageSize]);
  var lCustomers := TMVCActiveRecord.SelectRQL<TCustomer>(lRQL, 100);
  Result := OKResponse(
    ObjectDict()
      .Add('customers', lCustomers)
      .Add('_pagination', GetPaginationData(lPage,
        lCustomers.Count, lPageSize, '/api/customers?page=($page)')));
end;

function TCustomersController.GetCustomersCursorBased(
  const Cursor: Integer; const PageSize: Integer): IMVCResponse;
begin
  var lPageSize := EnsureRange(PageSize, 1, MAX_PAGE_SIZE);
  var lCustomers := TMVCActiveRecord.Select<TCustomer>(
    'select * from customers where id > :cursor ' +
    'order by id limit :page_size', [Cursor, lPageSize]);
  var lNext := StrDict;
  if lCustomers.Count > 0 then
  begin
    var lLastCursor := lCustomers.Last.ID.Value;
    lNext.Add('next', Format(
      '/api/customers/cursorbased?cursor=%d&page_size=%d',
      [lLastCursor, lPageSize]));
  end;
  Result := OKResponse(
    ObjectDict()
      .Add('customers', lCustomers)
      .Add('_links', lNext));
end;

function TCustomersController.GetCustomer(const ID: Integer): TCustomer;
begin
  Result := TMVCActiveRecord.GetByPK<TCustomer>(ID);
end;

function TCustomersController.UpdateCustomer(const ID: Integer;
  const Customer: TCustomer): TUpdateResult;
begin
  Customer.ID := ID;
  try
    Customer.Update();
  except
    on E: EMVCActiveRecordVersionedItemNotFound do
      raise EMVCException.Create(HTTP_STATUS.PreconditionFailed,
        'Stale version: the record changed since you read it. ' +
        'Re-read it and retry.');
  end;
  Result.Status := 'updated';
  Result.ObjVersion := Customer.ObjVersion;
end;

end.
