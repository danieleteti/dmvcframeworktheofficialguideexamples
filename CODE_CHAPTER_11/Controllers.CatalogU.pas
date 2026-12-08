// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.CatalogU;

interface

uses
  System.Generics.Collections,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.ActiveRecord,
  MVCFramework.Serializer.Commons,
  EntitiesU;

type
  [MVCNameCase(ncCamelCase)]
  TPatchReport = class
  private
    fChangedFields: TArray<string>;
    fStatementSent: Boolean;
    fUpdatedBy: string;
    fUpdatedAt: TDateTime;
  public
    property ChangedFields: TArray<string> read fChangedFields
      write fChangedFields;
    property StatementSent: Boolean read fStatementSent write fStatementSent;
    property UpdatedBy: string read fUpdatedBy write fUpdatedBy;
    property UpdatedAt: TDateTime read fUpdatedAt write fUpdatedAt;
  end;

  [MVCNameCase(ncCamelCase)]
  TGuardResult = class
  private
    fCall: string;
    fRaised: string;
  public
    property Call: string read fCall write fCall;
    property Raised: string read fRaised write fRaised;
  end;

  [MVCPath('/api')]
  TCatalogController = class(TMVCController)
  protected
    procedure OnBeforeAction(aContext: TWebContext; const aActionName: string;
      var AHandled: Boolean); override;
    procedure OnAfterAction(aContext: TWebContext;
      const aActionName: string); override;
  public
    [MVCPath('/customers')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomers: TObjectList<TCustomer>;

    [MVCPath('/customers')]
    [MVCHTTPMethod([httpPOST])]
    function CreateCustomer(
      const [MVCFromBody] Customer: TCustomer): IMVCResponse;

    [MVCPath('/customers/($ID)')]
    [MVCHTTPMethod([httpPATCH])]
    function PatchCustomer(const ID: Integer): TPatchReport;

    [MVCPath('/customers/($ID)')]
    [MVCHTTPMethod([httpDELETE])]
    function DeleteCustomer(const ID: Integer): IMVCResponse;

    [MVCPath('/customers/($ID)/restore')]
    [MVCHTTPMethod([httpPOST])]
    function RestoreCustomer(const ID: Integer): TCustomer;

    [MVCPath('/customers/deleted')]
    [MVCHTTPMethod([httpGET])]
    function GetDeletedCustomers: TObjectList<TCustomer>;

    [MVCPath('/customers/recent')]
    [MVCHTTPMethod([httpGET])]
    function GetRecentCustomers: TObjectList<TCustomer>;

    [MVCPath('/books/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetBook(const ID: Integer): TBookOutput;

    [MVCPath('/books')]
    [MVCHTTPMethod([httpPOST])]
    function CreateBook(
      const [MVCFromBody] Book: TBookInput): IMVCResponse;

    [MVCPath('/books/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    function UpdateBook(const ID: Integer;
      const [MVCFromBody] Book: TBookInput): TBookOutput;

    [MVCPath('/notices/overdue')]
    [MVCHTTPMethod([httpGET])]
    function GetOverdueNotices: TObjectList<TOverdueNotice>;

    [MVCPath('/notices/reservations')]
    [MVCHTTPMethod([httpGET])]
    function GetReservationNotices: TObjectList<TReservationNotice>;

    [MVCPath('/notices/overdue')]
    [MVCHTTPMethod([httpPOST])]
    function CreateOverdueNotice(
      const [MVCFromBody] Notice: TOverdueNotice): IMVCResponse;

    [MVCPath('/cards')]
    [MVCHTTPMethod([httpPOST])]
    function CreateCard(
      const [MVCFromBody] Card: TLibraryCard): IMVCResponse;

    [MVCPath('/cards/($ID)')]
    [MVCHTTPMethod([httpDELETE])]
    function DeleteCard(const ID: TGUID): IMVCResponse;

    [MVCPath('/staff')]
    [MVCHTTPMethod([httpGET])]
    function GetStaff(
      const [MVCFromQueryString('q', '')] RQL: string)
      : TObjectList<TStaffMember>;

    [MVCPath('/books/($BookID)/tags/($Tag)')]
    [MVCHTTPMethod([httpPUT])]
    function UpsertBookTag(const BookID: Integer;
      const Tag: string): IMVCResponse;

    [MVCPath('/diagnostics/guards')]
    [MVCHTTPMethod([httpGET])]
    function GetGuards: TObjectList<TGuardResult>;
  end;

implementation

uses
  System.SysUtils,
  System.DateUtils,
  JsonDataObjects,
  Data.DB,
  MVCFramework.RQL.Parser,
  MVCFramework.Logger;

procedure TCatalogController.OnBeforeAction(aContext: TWebContext;
  const aActionName: string; var AHandled: Boolean);
begin
  inherited;
  TMVCActiveRecord.SetCurrentUser(
    aContext.Request.Headers['X-User']);
end;

procedure TCatalogController.OnAfterAction(aContext: TWebContext;
  const aActionName: string);
begin
  TMVCActiveRecord.SetCurrentUser('');
  inherited;
end;

function TCatalogController.GetCustomers: TObjectList<TCustomer>;
begin
  Result := TMVCActiveRecord.SelectRQL<TCustomer>('sort(+lastname)', 100);
end;

function TCatalogController.CreateCustomer(
  const [MVCFromBody] Customer: TCustomer): IMVCResponse;
begin
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Customer.Insert;
  Result := CreatedResponse(
    '/api/customers/' + Customer.ID.Value.ToString, Customer);
end;

function TCatalogController.PatchCustomer(const ID: Integer): TPatchReport;
var
  lCustomer: TCustomer;
  lBody: JsonDataObjects.TJsonObject;
begin
  lCustomer := TMVCActiveRecord.GetByPK<TCustomer>(ID);
  try
    lBody := StrToJSONObject(Context.Request.Body);
    try
      if lBody.Contains('firstName') then
        lCustomer.FirstName := lBody.S['firstName'];
      if lBody.Contains('lastName') then
        lCustomer.LastName := lBody.S['lastName'];
      if lBody.Contains('email') then
        lCustomer.Email := lBody.S['email'];
      if lBody.Contains('note') then
        lCustomer.Note := lBody.S['note'];
    finally
      lBody.Free;
    end;

    Result := TPatchReport.Create;
    Result.ChangedFields := lCustomer.GetChangedFields;
    Result.StatementSent := lCustomer.IsChanged;

    var lCtx := TMVCActiveRecord.UseTransactionContext;
    lCustomer.UpdateIfChanged;

    Result.UpdatedBy := lCustomer.UpdatedBy.ValueOrDefault;
    Result.UpdatedAt := lCustomer.UpdatedAt;
  finally
    lCustomer.Free;
  end;
end;

function TCatalogController.DeleteCustomer(const ID: Integer): IMVCResponse;
var
  lCustomer: TCustomer;
begin
  lCustomer := TMVCActiveRecord.GetByPK<TCustomer>(ID);
  try
    var lCtx := TMVCActiveRecord.UseTransactionContext;
    lCustomer.Delete;
  finally
    lCustomer.Free;
  end;
  Result := NoContentResponse;
end;

function TCatalogController.RestoreCustomer(const ID: Integer): TCustomer;
begin
  TMVCActiveRecord.IncludeSoftDeleted(True);
  try
    Result := TMVCActiveRecord.GetByPK<TCustomer>(ID);
  finally
    TMVCActiveRecord.IncludeSoftDeleted(False);
  end;
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Result.Restore;
end;

function TCatalogController.GetDeletedCustomers: TObjectList<TCustomer>;
begin
  TMVCActiveRecord.IncludeSoftDeleted(True);
  try
    Result := TMVCActiveRecord.Where<TCustomer>('deleted_at is not null', []);
  finally
    TMVCActiveRecord.IncludeSoftDeleted(False);
  end;
end;

function TCatalogController.GetRecentCustomers: TObjectList<TCustomer>;
begin
  Result := TMVCActiveRecord.SelectByNamedQuery<TCustomer>(
    'RecentlyRegistered', [], []);
end;

function TCatalogController.GetBook(const ID: Integer): TBookOutput;
begin
  Result := TMVCActiveRecord.GetByPK<TBookOutput>(ID);
end;

function TCatalogController.CreateBook(
  const [MVCFromBody] Book: TBookInput): IMVCResponse;
var
  lID: Int64;
begin
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Book.Insert;
  lID := Book.ID.Value;
  Result := CreatedResponse('/api/books/' + lID.ToString,
    TMVCActiveRecord.GetByPK<TBookOutput>(lID));
end;

function TCatalogController.UpdateBook(const ID: Integer;
  const [MVCFromBody] Book: TBookInput): TBookOutput;
begin
  Book.ID := ID;
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Book.Update;
  Result := TMVCActiveRecord.GetByPK<TBookOutput>(ID);
end;

function TCatalogController.GetOverdueNotices: TObjectList<TOverdueNotice>;
begin
  Result := TMVCActiveRecord.All<TOverdueNotice>;
end;

function TCatalogController.GetReservationNotices
  : TObjectList<TReservationNotice>;
begin
  Result := TMVCActiveRecord.All<TReservationNotice>;
end;

function TCatalogController.CreateOverdueNotice(
  const [MVCFromBody] Notice: TOverdueNotice): IMVCResponse;
begin
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Notice.Insert;
  Result := CreatedResponse(
    '/api/notices/overdue/' + Notice.ID.Value.ToString, Notice);
end;

function TCatalogController.CreateCard(
  const [MVCFromBody] Card: TLibraryCard): IMVCResponse;
begin
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Card.Insert;
  Result := CreatedResponse(
    '/api/cards/' + Card.ID.ToString.Trim(['{', '}']).ToLower, Card);
end;

function TCatalogController.DeleteCard(const ID: TGUID): IMVCResponse;
begin
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  ToFree<TLibraryCard>(TMVCActiveRecord.GetByPK<TLibraryCard>(ID)).Delete;
  Result := NoContentResponse;
end;

function TCatalogController.GetStaff(
  const RQL: string): TObjectList<TStaffMember>;
begin
  try
    Result := TMVCActiveRecord.SelectRQL<TStaffMember>(RQL, 20);
  except
    on E: ERQLException do
      raise EMVCException.Create(HTTP_STATUS.BadRequest, E.Message);
  end;
end;

function TCatalogController.UpsertBookTag(const BookID: Integer;
  const Tag: string): IMVCResponse;
var
  lQuery: TSQLQueryWithName;
  lAssignedBy: string;
begin
  if not TMVCActiveRecord.TryGetSQLQuery<TBookTag>('Upsert', lQuery) then
    raise EMVCException.Create(HTTP_STATUS.NotImplemented,
      'No upsert is declared for the active backend');

  lAssignedBy := TMVCActiveRecord.GetCurrentUser;
  if lAssignedBy.IsEmpty then
    lAssignedBy := 'catalog';

  var lCtx := TMVCActiveRecord.UseTransactionContext;
  TMVCActiveRecord.ExecSQL(lQuery.SQLText, [BookID, Tag, lAssignedBy]);

  Result := OKResponse(
    TMVCActiveRecord.GetByPKs<TBookTag>([BookID, Tag]));
end;

function TCatalogController.GetGuards: TObjectList<TGuardResult>;

  procedure Probe(const AList: TObjectList<TGuardResult>;
    const ACall: string; const AProc: TProc);
  var
    lResult: TGuardResult;
  begin
    lResult := TGuardResult.Create;
    lResult.Call := ACall;
    try
      AProc();
      lResult.Raised := '(nothing was raised)';
    except
      on E: Exception do
        lResult.Raised := E.ClassName + ': ' + E.Message;
    end;
    AList.Add(lResult);
  end;

var
  lTag: TBookTag;
  lBook: TBookOutput;
  lCustomer: TCustomer;
begin
  Result := TObjectList<TGuardResult>.Create(True);
  lTag := TBookTag.Create;
  lBook := TBookOutput.Create;
  lCustomer := TCustomer.Create;
  try
    lTag.BookID := 15;
    lTag.Tag := 'poetry';
    Probe(Result, 'TBookTag.GetPK',
      procedure begin lTag.GetPK end);
    Probe(Result, 'TBookTag.LoadByPK(15)',
      procedure begin lTag.LoadByPK(15) end);
    Probe(Result, 'TBookTag.LoadByPKs([15])',
      procedure begin lTag.LoadByPKs([15]) end);
    Probe(Result, 'TBookTag.IsNew',
      procedure begin lTag.IsNew end);
    Probe(Result, 'TBookTag.Store',
      procedure begin lTag.Store end);
    Probe(Result, 'TBookTag.PrimaryKeyIsAutogenerated := True',
      procedure begin lTag.PrimaryKeyIsAutogenerated := True end);
    Probe(Result, 'TBookTag.UpdateIfChanged  (no [MVCChangeTracking])',
      procedure begin lTag.UpdateIfChanged end);
    Probe(Result, 'TBookTag.Restore  (no [MVCSoftDeleted])',
      procedure begin lTag.Restore end);
    Probe(Result, 'TCustomer.Restore  (deletedAt is null)',
      procedure begin lCustomer.Restore end);
    Probe(Result, 'TBookOutput.Insert  ([MVCEntityActions([eaRetrieve])])',
      procedure begin lBook.Insert end);
  finally
    lCustomer.Free;
    lBook.Free;
    lTag.Free;
  end;
end;

end.
