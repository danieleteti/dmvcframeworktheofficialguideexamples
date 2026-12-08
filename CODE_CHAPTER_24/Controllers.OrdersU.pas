// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.OrdersU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons;

type
  TOrderResponse = record
    OrderId: Integer;
    Customer: String;
    Amount: Currency;
    Status: String;
  end;

  [MVCNameCase(ncCamelCase)]
  TOrderRequest = class
  private
    FCustomer: string;
    FNote: string;
    FPaymentToken: string;
  public
    property Customer: string read FCustomer write FCustomer;
    property Note: string read FNote write FNote;
    property PaymentToken: string read FPaymentToken write FPaymentToken;
  end;

  [MVCPath('/api/orders')]
  TOrdersController = class(TMVCController)
  public
    [MVCPath('/($OrderId)')]
    [MVCHTTPMethod([httpGET])]
    function GetOrder(const OrderId: Integer): TOrderResponse;

    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    function CreateOrder([MVCFromBody] const Order: TOrderRequest): IMVCResponse;

    [MVCPath('/($OrderId)/cancel')]
    [MVCHTTPMethod([httpPOST])]
    function CancelOrder(const OrderId: Integer): TOrderResponse;
  end;

implementation

uses
  System.SysUtils,
  LoggerPro,
  MVCFramework.Logger,
  MetricsU;

const
  ORDERS_TAG = 'orders';

function TOrdersController.GetOrder(
  const OrderId: Integer): TOrderResponse;
begin
  Log.Info('order retrieved', ORDERS_TAG, [
    LogParam.I('order_id', OrderId),
    LogParam.S('customer', 'Daniele')]);

  Metrics.Inc('orders_served_total');

  Result.OrderId := OrderId;
  Result.Customer := 'Daniele';
  Result.Amount := 49.90;
  Result.Status := 'CONFIRMED';
end;

function TOrdersController.CreateOrder(
  const Order: TOrderRequest): IMVCResponse;
begin
  Log.Info('order created', ORDERS_TAG, [
    LogParam.S('customer', Order.Customer)]);
  Result := CreatedResponse('/api/orders/43',
    StrDict(['orderId', 'customer', 'note'],
      ['43', Order.Customer, Order.Note]));
end;

function TOrdersController.CancelOrder(
  const OrderId: Integer): TOrderResponse;
begin
  if OrderId <= 0 then
  begin
    Log.Warn('cancel rejected: invalid order id', ORDERS_TAG, [
      LogParam.I('order_id', OrderId)]);
    raise EMVCException.Create(HTTP_STATUS.BadRequest,
      'Order id must be a positive integer');
  end;

  Log.Info('order cancelled', ORDERS_TAG, [
    LogParam.I('order_id', OrderId)]);
  Metrics.Inc('orders_cancelled_total');

  Result.OrderId := OrderId;
  Result.Customer := 'Daniele';
  Result.Amount := 0;
  Result.Status := 'CANCELLED';
end;

end.
