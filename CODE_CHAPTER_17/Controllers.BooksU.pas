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
  MVCFramework.Swagger.Commons,
  EntitiesU;

type
  [MVCPath('/api/books')]
  TBooksController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    [MVCSwagSummary('Books', 'List all books', 'listBooks')]
    [MVCSwagResponses(200, 'The full catalog', TBook, True)]
    function GetBooks: TBooks;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpGET])]
    [MVCSwagSummary('Books', 'Get a single book', 'getBook')]
    [MVCSwagParam(plPath, 'ID', 'Book identifier', ptInteger)]
    [MVCSwagResponses(200, 'The requested book', TBook)]
    [MVCSwagResponses(404, 'Book not found', TMVCErrorResponse)]
    function GetBookByID(const ID: Integer): TBook;

    // A functional action whose request body is documented as a
    // record. The record drives the schema; the body is read into
    // the record by hand (see AddBook in the implementation).
    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    [MVCSwagSummary('Books', 'Add a book', 'addBook')]
    [MVCSwagParam(plBody, 'body', 'The book to add',
      'EntitiesU.TBookRequest')]
    [MVCSwagResponses(201, 'The created book', TBook)]
    function AddBook: TBook;

    // A protected functional action that returns a record.
    [MVCPath('/($ID)/loans')]
    [MVCHTTPMethod([httpPOST])]
    [MVCRequiresAuthentication]
    [MVCSwagSummary('Loans', 'Borrow a book', 'borrowBook')]
    [MVCSwagParam(plPath, 'ID', 'Book identifier', ptInteger)]
    [MVCSwagParam(plQuery, 'borrower', 'Borrower name',
      ptString)]
    [MVCSwagResponses('EntitiesU.TLoanReceipt', 200,
      'The loan receipt')]
    [MVCSwagResponses(401, 'Missing or invalid token',
      TMVCErrorResponse)]
    function BorrowBook(const ID: Integer): TLoanReceipt;

    // Overloaded action. Same Delphi name, two routes/verbs.
    [MVCPath('/search/($Title)')]
    [MVCHTTPMethod([httpGET])]
    [MVCSwagSummary('Books', 'Search by title', 'searchByTitle')]
    [MVCSwagParam(plPath, 'Title', 'Title fragment', ptString)]
    [MVCSwagResponses(200, 'Matching books', TBook, True)]
    function Search(const Title: string): TBooks; overload;

    [MVCPath('/search')]
    [MVCHTTPMethod([httpGET])]
    [MVCSwagSummary('Books', 'Search by year', 'searchByYear')]
    [MVCSwagParam(plQuery, 'year', 'Publication year',
      ptInteger)]
    [MVCSwagResponses(200, 'Matching books', TBook, True)]
    function Search(const [MVCFromQueryString('year')]
      Year: Integer): TBooks; overload;
  end;

implementation

uses
  System.SysUtils,
  System.Generics.Collections,
  JsonDataObjects;

function TBooksController.GetBooks: TBooks;
begin
  Result := SampleBooks;
end;

function TBooksController.GetBookByID(const ID: Integer): TBook;
var
  lBooks: TBooks;
  lBook: TBook;
begin
  Result := nil;
  lBooks := SampleBooks;
  try
    for lBook in lBooks do
      if lBook.ID = ID then
        Exit(lBooks.Extract(lBook));
  finally
    lBooks.Free;
  end;
  if Result = nil then
    raise EMVCException.Create(HTTP_STATUS.NotFound,
      'Book not found');
end;

function TBooksController.AddBook: TBook;
var
  lJSON: TJsonObject;
  lRequest: TBookRequest;
begin
  // Records are perfect for documenting a schema, but the
  // runtime body binder ([MVCFromBody]) needs a class. So I read
  // the body into the record explicitly.
  lJSON := TJsonObject.Parse(Context.Request.Body) as TJsonObject;
  try
    lRequest.Title := lJSON.S['title'];
    lRequest.Author := lJSON.S['author'];
    lRequest.Year := lJSON.I['year'];
  finally
    lJSON.Free;
  end;
  Result := TBook.Create;
  Result.ID := 99;
  Result.Title := lRequest.Title;
  Result.Author := lRequest.Author;
  Result.Year := lRequest.Year;
  Result.Available := True;
end;

function TBooksController.BorrowBook(
  const ID: Integer): TLoanReceipt;
var
  lBorrower: string;
begin
  lBorrower := Context.Request.QueryStringParam('borrower');
  if lBorrower.IsEmpty then
    lBorrower := 'Anonymous';
  Result.BookID := ID;
  Result.Title := 'The Pragmatic Programmer';
  Result.Borrower := lBorrower;
  Result.DueInDays := 30;
end;

function TBooksController.Search(const Title: string): TBooks;
var
  lBooks: TBooks;
  lBook: TBook;
begin
  Result := TBooks.Create(True);
  lBooks := SampleBooks;
  try
    for lBook in lBooks do
      if lBook.Title.ToLower.Contains(Title.ToLower) then
        Result.Add(lBooks.Extract(lBook));
  finally
    lBooks.Free;
  end;
end;

function TBooksController.Search(const Year: Integer): TBooks;
var
  lBooks: TBooks;
  lBook: TBook;
begin
  Result := TBooks.Create(True);
  lBooks := SampleBooks;
  try
    for lBook in lBooks do
      if lBook.Year = Year then
        Result.Add(lBooks.Extract(lBook));
  finally
    lBooks.Free;
  end;
end;

end.
