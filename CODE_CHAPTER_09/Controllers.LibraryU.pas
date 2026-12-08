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
    [MVCPath('/books')]
    [MVCHTTPMethod([httpGET])]
    function GetBooks: TObjectList<TBook>;

    [MVCPath('/books/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetBook(const ID: Integer): TBook;

    [MVCPath('/books')]
    [MVCHTTPMethod([httpPOST])]
    function CreateBook(const [MVCFromBody] Book: TBook): IMVCObjectDictionary;

    [MVCPath('/books/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    function UpdateBook(const ID: Integer;
      const [MVCFromBody] Book: TBook): TBook;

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

    [MVCPath('/customers/active')]
    [MVCHTTPMethod([httpGET])]
    function GetActiveCustomers: TObjectList<TActiveCustomer>;

    [MVCPath('/customers/archived')]
    [MVCHTTPMethod([httpGET])]
    function GetArchivedCustomers: TObjectList<TArchivedCustomer>;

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
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Book.Insert;
  Book.Refresh;
  Result := ObjectDict(False).Add('data', Book);
end;

function TLibraryController.UpdateBook(const ID: Integer;
  const [MVCFromBody] Book: TBook): TBook;
begin
  Book.ID := ID;
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  Book.Update;
  Book.Refresh;
  Result := Book;
end;

function TLibraryController.GetBookTags(
  const BookID: Integer): TObjectList<TBookTag>;
begin
  Result := TMVCActiveRecord.Where<TBookTag>('book_id = ?', [BookID]);
end;

function TLibraryController.GetBookTag(const BookID: Integer;
  const Tag: string): TBookTag;
begin
  Result := TMVCActiveRecord.GetByPKs<TBookTag>([BookID, Tag]);
end;

function TLibraryController.CreateBookTag(const BookID: Integer;
  const [MVCFromBody] BookTag: TBookTag): IMVCResponse;
begin
  BookTag.BookID := BookID;
  var lCtx := TMVCActiveRecord.UseTransactionContext;
  BookTag.Insert;
  Result := CreatedResponse(
    Format('/api/books/%d/tags/%s', [BookID, BookTag.Tag]),
    BookTag);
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
