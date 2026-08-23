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
  // Small result classes. They exist because some answers in this chapter
  // are about what the framework did, not about a row: which columns an
  // UPDATE would have carried, or which guard fired and with what message.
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
    // The audit columns read the current user from a per-thread slot, so
    // somebody has to put it there, and take it out again: the thread goes
    // back to the pool and the next request would inherit it.
    procedure OnBeforeAction(aContext: TWebContext; const aActionName: string;
      var AHandled: Boolean); override;
    procedure OnAfterAction(aContext: TWebContext;
      const aActionName: string); override;
  public
    // --- Audit, soft delete, change tracking -------------------------
    [MVCPath('/customers')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomers: TObjectList<TCustomer>;

    [MVCPath('/customers')]
    [MVCHTTPMethod([httpPOST])]
    function CreateCustomer(
      const [MVCFromBody] Customer: TCustomer): IMVCResponse;

    // Applies only the fields present in the body, then reports what change
    // tracking noticed and whether a statement was sent at all.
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

    // --- Named query, resolved per backend ---------------------------
    [MVCPath('/customers/recent')]
    [MVCHTTPMethod([httpGET])]
    function GetRecentCustomers: TObjectList<TCustomer>;

    // --- Input model in, output model out ----------------------------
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

    // --- One table, two kinds of row ---------------------------------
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

    // --- The one statement ActiveRecord will not generate -------------
    [MVCPath('/books/($BookID)/tags/($Tag)')]
    [MVCHTTPMethod([httpPUT])]
    function UpsertBookTag(const BookID: Integer;
      const Tag: string): IMVCResponse;

    // --- Proofs, not demonstrations ----------------------------------
    // Each of these calls something the framework is supposed to refuse,
    // and reports the refusal. None of them touches the database.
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
  MVCFramework.Logger;

{ TCatalogController }

procedure TCatalogController.OnBeforeAction(aContext: TWebContext;
  const aActionName: string; var AHandled: Boolean);
begin
  inherited;
  // Chapter 12 replaces this header with a real identity. Until then the
  // caller states who they are, which is enough to watch the audit columns
  // fill themselves.
  TMVCActiveRecord.SetCurrentUser(
    aContext.Request.Headers['X-User']);
end;

procedure TCatalogController.OnAfterAction(aContext: TWebContext;
  const aActionName: string);
begin
  // Not optional. Without this line the next request served by this pooled
  // thread inherits the previous user, and the audit trail blames the wrong
  // person, which is worse than having no audit trail at all.
  TMVCActiveRecord.SetCurrentUser('');
  inherited;
end;

function TCatalogController.GetCustomers: TObjectList<TCustomer>;
begin
  // No "where deleted_at is null" anywhere: the soft-delete attribute puts
  // it into every statement the framework generates.
  Result := TMVCActiveRecord.SelectRQL<TCustomer>('sort(+lastname)', 100);
end;

function TCatalogController.CreateCustomer(
  const [MVCFromBody] Customer: TCustomer): IMVCResponse;
begin
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Customer.Insert;
  // AOwns is False: the framework already owns the [MVCFromBody] object.
  Result := CreatedResponse(
    '/api/customers/' + Customer.ID.Value.ToString, Customer, False);
end;

function TCatalogController.PatchCustomer(const ID: Integer): TPatchReport;
var
  lCustomer: TCustomer;
  lBody: JsonDataObjects.TJsonObject;
begin
  lCustomer := TMVCActiveRecord.GetByPK<TCustomer>(ID);
  try
    // A PATCH assigns only what the body carries. Everything else keeps the
    // value that was loaded, which is what makes the tracking snapshot
    // meaningful: an untouched field is genuinely untouched.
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
    // Sends nothing at all when nothing changed, instead of an UPDATE that
    // would still fire triggers and still bump the audit columns.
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
    // Reads as a delete, generates an UPDATE that sets deleted_at.
    lCustomer.Delete;
  finally
    lCustomer.Free;
  end;
  Result := NoContentResponse;
end;

function TCatalogController.RestoreCustomer(const ID: Integer): TCustomer;
begin
  // The row is invisible to a plain read, so the lookup has to say it wants
  // deleted rows too. The flag is per thread, and the finally is what keeps
  // it from leaking into the next request on this thread.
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
  // Two statements are declared for this name, one for PostgreSQL and one
  // for Firebird. Which one runs is decided by the active connection, and
  // this line does not know or care.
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
  // The re-read is not waste. It is what puts created_at, the generated
  // title_upper and the starting version into the response, none of which
  // the client could have known and none of which it is allowed to write.
  Result := CreatedResponse('/api/books/' + lID.ToString,
    TMVCActiveRecord.GetByPK<TBookOutput>(lID));
end;

function TCatalogController.UpdateBook(const ID: Integer;
  const [MVCFromBody] Book: TBookInput): TBookOutput;
begin
  // Identity from the URL, never from the body.
  Book.ID := ID;
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Book.Update;
  Result := TMVCActiveRecord.GetByPK<TBookOutput>(ID);
end;

function TCatalogController.GetOverdueNotices: TObjectList<TOverdueNotice>;
begin
  // No filter written here: the partition clause is part of the mapping.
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
  // notice_kind is not a property of TOverdueNotice and is never assigned
  // by this code. The partition sets it.
  Notice.Insert;
  Result := CreatedResponse(
    '/api/notices/overdue/' + Notice.ID.Value.ToString, Notice, False);
end;

function TCatalogController.UpsertBookTag(const BookID: Integer;
  const Tag: string): IMVCResponse;
var
  lQuery: TSQLQueryWithName;
  lAssignedBy: string;
begin
  // "Set the tag, whether or not it is already there" is one statement in
  // every database and a different statement in each. ActiveRecord does not
  // generate it, so the class declares one per backend and this code asks
  // for it by name.
  if not TMVCActiveRecord.TryGetSQLQuery<TBookTag>('Upsert', lQuery) then
    raise EMVCException.Create(HTTP_STATUS.NotImplemented,
      'No upsert is declared for the active backend');

  lAssignedBy := TMVCActiveRecord.GetCurrentUser;
  if lAssignedBy.IsEmpty then
    lAssignedBy := 'catalog';

  var lCtx := TMVCActiveRecord.UseTransactionContext;
  // CurrentConnection is the connection of this thread, the same one the
  // entity would use, so the statement joins the transaction above.
  TMVCActiveRecord.CurrentConnection.ExecSQL(
    lQuery.SQLText, [BookID, Tag, lAssignedBy]);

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
begin
  Result := TObjectList<TGuardResult>.Create(True);
  lTag := TBookTag.Create;
  lBook := TBookOutput.Create;
  try
    lTag.BookID := 15;
    lTag.Tag := 'poetry';
    // Every one of these fires off the table map, built from RTTI, so not a
    // single statement reaches the database.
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
    // And the other kind of refusal: a class that declares which actions it
    // permits, asked to do one it does not.
    Probe(Result, 'TBookOutput.Insert  ([MVCEntityActions([eaRetrieve])])',
      procedure begin lBook.Insert end);
  finally
    lBook.Free;
    lTag.Free;
  end;
end;

end.
