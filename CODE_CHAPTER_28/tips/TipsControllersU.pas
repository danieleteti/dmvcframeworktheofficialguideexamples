// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit TipsControllersU;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  MVCFramework.Nullables;

type
  [MVCNameCase(ncLowerCase)]
  TReader = class
  private
    fFirstName: string;
    fMiddleName: NullableString;
  public
    property FirstName: string read fFirstName write fFirstName;
    property MiddleName: NullableString read fMiddleName write fMiddleName;
  end;

  [MVCNameCase(ncCamelCase)]
  TFinePayment = class
  private
    fReaderID: Integer;
    fAmount: Currency;
  public
    property ReaderID: Integer read fReaderID write fReaderID;
    property Amount: Currency read fAmount write fAmount;
  end;

  TIdempotencyStore = class
  private
    class var fLock: TObject;
    class var fReceipts: TDictionary<string, string>;
  public
    class constructor Create;
    class destructor Destroy;
    class function TryGet(const AKey: string; out AReceipt: string): Boolean;
    class procedure Remember(const AKey, AReceipt: string);
  end;

  [MVCPath('/api/fines')]
  TFinesController = class(TMVCController)
  private
    function DoCharge(const Payment: TFinePayment): string;
  public
    [MVCPath('/payments')]
    [MVCHTTPMethod([httpPOST])]
    function PayFine(
      const [MVCFromBody] Payment: TFinePayment): IMVCResponse;
  end;

  [MVCPath('/')]
  TRootController = class(TMVCController)
  public
    [MVCPath('/')]
    [MVCHTTPMethod([httpGET])]
    function Index: IMVCResponse;

    [MVCPath('/health')]
    [MVCHTTPMethod([httpGET])]
    function Health: IMVCResponse;
  end;

  [MVCPath('/api')]
  TTipsController = class(TMVCController)
  public
    [MVCPath('/reason/($Code)')]
    [MVCHTTPMethod([httpGET])]
    function Reason(const Code: Integer): IMVCResponse;

    [MVCPath('/readers/1')]
    [MVCHTTPMethod([httpGET])]
    function GetReader: TReader;
  end;

implementation

uses
  System.SyncObjs,
  JsonDataObjects;

var
  gReceiptNumber: Integer = 1000;

class constructor TIdempotencyStore.Create;
begin
  fLock := TObject.Create;
  fReceipts := TDictionary<string, string>.Create;
end;

class destructor TIdempotencyStore.Destroy;
begin
  fReceipts.Free;
  fLock.Free;
end;

class function TIdempotencyStore.TryGet(const AKey: string;
  out AReceipt: string): Boolean;
begin
  TMonitor.Enter(fLock);
  try
    Result := fReceipts.TryGetValue(AKey, AReceipt);
  finally
    TMonitor.Exit(fLock);
  end;
end;

class procedure TIdempotencyStore.Remember(const AKey, AReceipt: string);
begin
  TMonitor.Enter(fLock);
  try
    fReceipts.AddOrSetValue(AKey, AReceipt);
  finally
    TMonitor.Exit(fLock);
  end;
end;

function TFinesController.DoCharge(const Payment: TFinePayment): string;
begin
  var lReceipt := TJsonObject.Create;
  try
    lReceipt.I['receipt'] := TInterlocked.Increment(gReceiptNumber);
    lReceipt.I['readerId'] := Payment.ReaderID;
    lReceipt.F['amount'] := Payment.Amount;
    Result := lReceipt.ToJSON;
  finally
    lReceipt.Free;
  end;
end;

function TFinesController.PayFine(
  const Payment: TFinePayment): IMVCResponse;
begin
  var lKey := Context.Request.Headers['Idempotency-Key'];
  if lKey.IsEmpty then
    raise EMVCException.Create(HTTP_STATUS.BadRequest,
      'Missing Idempotency-Key header');

  var lReceipt: string;
  if TIdempotencyStore.TryGet(lKey, lReceipt) then
    Exit(OKResponse(StrToJSONObject(lReceipt)));

  lReceipt := DoCharge(Payment);
  TIdempotencyStore.Remember(lKey, lReceipt);
  Result := CreatedResponse('', StrToJSONObject(lReceipt));
end;

function TRootController.Index: IMVCResponse;
begin
  Result := RedirectResponse('/app/index.html');
end;

function TRootController.Health: IMVCResponse;
begin
  Result := OKResponse(StrDict(['status'], ['up']));
end;

function TTipsController.Reason(const Code: Integer): IMVCResponse;
begin
  var lReason := HTTP_STATUS.ReasonStringFor(Code);
  Result := OKResponse(StrDict(['code', 'reason'],
    [Code.ToString, lReason]));
end;

function TTipsController.GetReader: TReader;
begin
  Result := TReader.Create;
  Result.FirstName := 'Bruce';
end;

end.
