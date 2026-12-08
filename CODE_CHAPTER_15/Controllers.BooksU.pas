// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.BooksU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  System.Generics.Collections,
  EntitiesU;

type
  [MVCPath('/api/books')]
  TBooksController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetBooks: TObjectList<TBook>;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetBookByID(const ID: Integer): TBookAndAuthor;

    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    function CreateBook(
      [MVCFromBody] const Book: TBook): IMVCResponse;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    function UpdateBookByID(const ID: Integer;
      [MVCFromBody] const Book: TBook): IMVCResponse;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpDELETE])]
    function DeleteBookByID(const ID: Integer): IMVCResponse;
  end;

implementation

uses
  System.SysUtils,
  MVCFramework.Logger,
  MVCFramework.ActiveRecord,
  UsersU;

procedure RequireLibrarian(const AContext: TWebContext);
begin
  if not AContext.LoggedUser.Roles.Contains(ROLE_LIBRARIAN) then
  begin
    raise EMVCException.Create(HTTP_STATUS.Forbidden,
      'Librarian role required for this operation');
  end;
end;

function TBooksController.GetBooks: TObjectList<TBook>;
var
  lRQL: string;
begin
  lRQL := Context.Request.QueryStringParam('q');
  if lRQL.IsEmpty then
  begin
    lRQL := 'sort(+title)';
  end;
  Result := TMVCActiveRecord.SelectRQL<TBook>(lRQL, 100);
end;

function TBooksController.GetBookByID(
  const ID: Integer): TBookAndAuthor;
begin
  Result := TMVCActiveRecord.SelectOne<TBookAndAuthor>(
    'SELECT b.*, a.full_name FROM books b ' +
    'JOIN authors a ON b.author_id = a.id WHERE b.id = ?',
    [ID], False);
  if Result = nil then
  begin
    raise EMVCException.Create(HTTP_STATUS.NotFound,
      'Book not found');
  end;
end;

function TBooksController.CreateBook(
  [MVCFromBody] const Book: TBook): IMVCResponse;
begin
  RequireLibrarian(Context);
  Book.Insert;
  LogI('Created book ' + Book.ID.ToString);
  Result := CreatedResponse('/api/books/' + Book.ID.ToString,
    'Book created');
end;

function TBooksController.UpdateBookByID(const ID: Integer;
  [MVCFromBody] const Book: TBook): IMVCResponse;
begin
  RequireLibrarian(Context);
  Book.ID := ID;
  Book.Update;
  Result := NoContentResponse;
end;

function TBooksController.DeleteBookByID(
  const ID: Integer): IMVCResponse;
var
  lBook: TBook;
begin
  RequireLibrarian(Context);
  lBook := TMVCActiveRecord.GetByPK<TBook>(ID, False);
  if lBook = nil then
  begin
    raise EMVCException.Create(HTTP_STATUS.NotFound,
      'Book not found');
  end;
  try
    lBook.Delete;
  finally
    lBook.Free;
  end;
  Result := NoContentResponse;
end;

end.
