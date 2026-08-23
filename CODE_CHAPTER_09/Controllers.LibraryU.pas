// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.LibraryU;

interface

uses
  System.Generics.Collections,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.ActiveRecord,
  MVCFramework.Serializer.Commons,
  EntitiesU;

type
  [MVCPath('/api')]
  TLibraryController = class(TMVCController)
  public
    // --- Mapping & field options -------------------------------------
    [MVCPath('/books')]
    [MVCHTTPMethod([httpGET])]
    function GetBooks: TObjectList<TBook>;

    [MVCPath('/books/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetBook(const ID: Integer): TBook;

    // Inserts a book inside a transaction context, then refreshes the
    // entity so the DB-generated columns (created_at, title_upper,
    // objversion) come back in the response.
    [MVCPath('/books')]
    [MVCHTTPMethod([httpPOST])]
    function CreateBook(const [MVCFromBody] Book: TBook): IMVCObjectDictionary;

    // --- Optimistic locking ------------------------------------------
    // Updates a book using the version carried in the body. If the row
    // was changed by someone else in the meantime the version no longer
    // matches and the framework refuses the write.
    [MVCPath('/books/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    function UpdateBook(const ID: Integer;
      const [MVCFromBody] Book: TBook): TBook;

    // --- Composite primary key ---------------------------------------
    // A book tag is identified by the pair (book_id, tag), so every
    // read, write and delete addresses two values instead of one.
    [MVCPath('/books/($BookID)/tags')]
    [MVCHTTPMethod([httpGET])]
    function GetBookTags(const BookID: Integer): TObjectList<TBookTag>;

    [MVCPath('/books/($BookID)/tags/($Tag)')]
    [MVCHTTPMethod([httpGET])]
    function GetBookTag(const BookID: Integer;
      const Tag: string): TBookTag;

    [MVCPath('/books/($BookID)/tags')]
    [MVCHTTPMethod([httpPOST])]
    function CreateBookTag(const BookID: Integer;
      const [MVCFromBody] BookTag: TBookTag): IMVCResponse;

    [MVCPath('/books/($BookID)/tags/($Tag)')]
    [MVCHTTPMethod([httpDELETE])]
    function DeleteBookTag(const BookID: Integer;
      const Tag: string): IMVCResponse;

    // --- Table filtering / partitioning ------------------------------
    [MVCPath('/customers/active')]
    [MVCHTTPMethod([httpGET])]
    function GetActiveCustomers: TObjectList<TActiveCustomer>;

    [MVCPath('/customers/archived')]
    [MVCHTTPMethod([httpGET])]
    function GetArchivedCustomers: TObjectList<TArchivedCustomer>;

    // --- foDoNotSelect demonstration ---------------------------------
    [MVCPath('/users')]
    [MVCHTTPMethod([httpGET])]
    function GetUsers: TObjectList<TUser>;
  end;

implementation

uses
  System.SysUtils;

function TLibraryController.GetBooks: TObjectList<TBook>;
begin
  Result := TMVCActiveRecord.All<TBook>;
end;

function TLibraryController.GetBook(const ID: Integer): TBook;
begin
  Result := TMVCActiveRecord.GetByPK<TBook>(ID);
end;

function TLibraryController.CreateBook(
  const [MVCFromBody] Book: TBook): IMVCObjectDictionary;
begin
  // UseTransactionContext opens a transaction tied to the current
  // connection. The interface commits on normal exit and rolls back if
  // an exception escapes the block.
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Book.Insert;
  // After Insert the foRefresh/foVersion columns are re-read, but a
  // belt-and-suspenders Refresh proves the round-trip to the database.
  Book.Refresh;
  Result := ObjectDict(False).Add('data', Book);
end;

function TLibraryController.UpdateBook(const ID: Integer;
  const [MVCFromBody] Book: TBook): TBook;
begin
  // The body carries the new values AND the version the client holds.
  // We trust the URL for the identity and let the version flow into the
  // UPDATE ... WHERE id = ? AND objversion = ? guard. If the row was
  // changed meanwhile the versions differ, zero rows match and the
  // framework raises EMVCActiveRecordVersionedItemNotFound.
  Book.ID := ID;
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Book.Update;
  Book.Refresh;
  Result := Book;
end;

function TLibraryController.GetBookTags(
  const BookID: Integer): TObjectList<TBookTag>;
begin
  // Nothing special: a composite key changes how you address ONE row,
  // not how you query many.
  Result := TMVCActiveRecord.Where<TBookTag>('book_id = ?', [BookID]);
end;

function TLibraryController.GetBookTag(const BookID: Integer;
  const Tag: string): TBookTag;
begin
  // GetByPK would raise here: the entity has more than one key column.
  // GetByPKs takes one value per PK column, in declaration order.
  Result := TMVCActiveRecord.GetByPKs<TBookTag>([BookID, Tag]);
end;

function TLibraryController.CreateBookTag(const BookID: Integer;
  const [MVCFromBody] BookTag: TBookTag): IMVCResponse;
begin
  // The URL owns the book, the body owns the tag. Neither key column is
  // database-generated: both values are written by the INSERT.
  BookTag.BookID := BookID;
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  BookTag.Insert;
  // AOwns=False: the framework already owns the [MVCFromBody] object and
  // frees it after the action. Letting the response own it too is a
  // double free.
  Result := CreatedResponse(
    Format('/api/books/%d/tags/%s', [BookID, BookTag.Tag]),
    BookTag, False);
end;

function TLibraryController.DeleteBookTag(const BookID: Integer;
  const Tag: string): IMVCResponse;
begin
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  ToFree<TBookTag>(
    TMVCActiveRecord.GetByPKs<TBookTag>([BookID, Tag])).Delete;
  Result := NoContentResponse;
end;

function TLibraryController.GetActiveCustomers: TObjectList<TActiveCustomer>;
begin
  Result := TMVCActiveRecord.All<TActiveCustomer>;
end;

function TLibraryController.GetArchivedCustomers
  : TObjectList<TArchivedCustomer>;
begin
  Result := TMVCActiveRecord.All<TArchivedCustomer>;
end;

function TLibraryController.GetUsers: TObjectList<TUser>;
begin
  Result := TMVCActiveRecord.All<TUser>;
end;

end.
