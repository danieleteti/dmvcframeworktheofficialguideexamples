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
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  System.Generics.Collections,
  EntitiesU,
  ServicesU;

type
  [MVCPath('/api/customers')]
  TCustomersController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetCustomers(
      [MVCInject] CustomerService: ICustomerService): IMVCResponse;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomerByID(const ID: Integer;
      [MVCInject] CustomerService: ICustomerService): IMVCResponse;

    [MVCPath('/greet/($Name)')]
    [MVCHTTPMethod([httpGET])]
    function GreetCustomer(const Name: String;
      [MVCInject] GreetingService: IGreetingService): String;
  end;

  [MVCPath('/api/clock')]
  TClockController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetClock(
      [MVCInject] ClockService: IClockService): IMVCResponse;
  end;

implementation

uses
  System.SysUtils,
  MVCFramework.Logger;

{ TCustomersController }

function TCustomersController.GetCustomers(
  CustomerService: ICustomerService): IMVCResponse;
begin
  Result := OkResponse(CustomerService.GetAll);
end;

function TCustomersController.GetCustomerByID(const ID: Integer;
  CustomerService: ICustomerService): IMVCResponse;
begin
  var lCustomer := CustomerService.GetByID(ID);
  if lCustomer = nil then
    Exit(NotFoundResponse);
  Result := OkResponse(lCustomer);
end;

function TCustomersController.GreetCustomer(const Name: String;
  GreetingService: IGreetingService): String;
begin
  Result := GreetingService.Greet(Name);
end;

{ TClockController }

function TClockController.GetClock(
  ClockService: IClockService): IMVCResponse;
begin
  // The Singleton ClockService keeps the same StartedAt across
  // every request, while ServerTime moves: that proves the
  // Singleton lifecycle is honored.
  var lInfo := TClockInfo.Create;
  lInfo.StartedAt := ClockService.StartedAt;
  lInfo.ServerTime := Now;
  lInfo.Uptime := ClockService.Uptime;
  Result := OkResponse(lInfo);
end;

end.
