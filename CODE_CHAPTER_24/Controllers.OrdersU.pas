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

  [MVCPath('/api/orders')]
  TOrdersController = class(TMVCController)
  public
    // Happy path: logs at INFO with a structured field and a tag,
    // and bumps a custom business metric.
    [MVCPath('/($OrderId)')]
    [MVCHTTPMethod([httpGET])]
    function GetOrder(const OrderId: Integer): TOrderResponse;

    // Logs at WARNING then raises, so the error path is observable
    // both in the logs and in the http_requests_errors_total metric.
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
  // Structured logging: a human message, machine-readable fields, and a
  // custom tag. Log is the ILogWriter behind the Log* helpers, and its
  // Info/Warn methods take a tag and a structured context together.
  Log.Info('order retrieved', ORDERS_TAG, [
    LogParam.I('order_id', OrderId),
    LogParam.S('customer', 'Daniele')]);

  // A custom business metric that shows up in the /metrics scrape.
  Metrics.Inc('orders_served_total');

  Result.OrderId := OrderId;
  Result.Customer := 'Daniele';
  Result.Amount := 49.90;
  Result.Status := 'CONFIRMED';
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
