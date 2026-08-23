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
  System.SysUtils;

function TCustomersController.GetCustomer(const ID: Integer): TCustomer;
begin
  // The returned objversion is the value the client must echo back
  // on the next PUT. Reading it is how the client learns "the version
  // I am about to edit".
  Result := TMVCActiveRecord.GetByPK<TCustomer>(ID);
end;

function TCustomersController.UpdateCustomer(const ID: Integer;
  const Customer: TCustomer): TUpdateResult;
begin
  Customer.ID := ID;
  try
    // Update only succeeds if objversion still matches the row in the
    // database. If someone else saved in the meantime, the WHERE clause
    // matches zero rows and the framework raises a versioned-not-found.
    Customer.Update();
  except
    on E: EMVCActiveRecordVersionedItemNotFound do
      // Translate the stale-version case into the conventional REST
      // answer for a mid-air collision: 412 Precondition Failed.
      raise EMVCException.Create(HTTP_STATUS.PreconditionFailed,
        'Stale version: the record changed since you read it. ' +
        'Re-read it and retry.');
  end;
  // The bumped version is what the client must echo on its next PUT,
  // so we hand it back.
  Result.Status := 'updated';
  Result.ObjVersion := Customer.ObjVersion;
end;

end.
