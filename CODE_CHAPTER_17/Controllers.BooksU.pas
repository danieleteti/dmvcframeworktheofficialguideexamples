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
  System.Classes,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Swagger.Commons,
  EntitiesU;

type
  [MVCPath('/api/books')]
  [MVCSWAGDefaultModel(TBook, 'Book', 'Books')]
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

    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    [MVCSwagSummary('Books', 'Add a book', 'addBook')]
    [MVCSwagParam(plBody, 'body', 'The book to add',
      'EntitiesU.TBookRequest')]
    [MVCSwagResponses(201, 'The created book', TBook)]
    function AddBook: TBook;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpPATCH])]
    [MVCSwagSummary('Books', 'Change some fields of a book',
      'patchBook')]
    [MVCSwagParam(plPath, 'ID', 'Book identifier', ptInteger)]
    [MVCSwagParam(plBody, 'body', 'Only the fields to change',
      TBookPatch)]
    [MVCSwagResponses(200, 'The changed book', TBook)]
    [MVCSwagResponses(404, 'Book not found', TMVCErrorResponse)]
    function PatchBook(const ID: Integer): TBook;

    [MVCPath('/($ID)/cover')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces('image/png')]
    [MVCSwagSummary('Books', 'The cover thumbnail', 'getCover')]
    [MVCSwagParam(plPath, 'ID', 'Book identifier', ptInteger)]
    [MVCSwagResponses(200, 'The cover, a PNG image')]
    [MVCSwagResponses(404, 'No cover for this book',
      TMVCErrorResponse)]
    function GetCover(const ID: Integer): TStream;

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

    [MVCPath('/shelf')]
    [MVCHTTPMethod([httpGET])]
    [MVCSwagSummary('Books', 'Books by shelf status', 'getShelf')]
    [MVCSwagParam(plQuery, 'status', 'Shelf status', ptArray,
      False, '', 'available,loaned')]
    [MVCSwagResponses(200, 'Success',
      SWAGUseDefaultControllerModel, True, True)]
    function GetShelf: IMVCResponse;

    [MVCPath('/import')]
    [MVCHTTPMethod([httpPOST])]
    [MVCSwagSummary('Books', 'Import a batch of books',
      'importBooks')]
    [MVCSwagParam(plBody, 'body', 'The books to import',
      TBookImport, ptArray)]
    [MVCSwagResponses(201, 'The imported books', TBook, True, True)]
    function ImportBooks(
      const [MVCFromBody] Books: TBookImports): IMVCResponse;

    [MVCPath('/searches')]
    [MVCHTTPMethod([httpQUERY])]
    [MVCSwagSummary('Books', 'Search by author', 'queryBooks')]
    [MVCSwagParam(plBody, 'body', 'Search criteria', TBookQuery)]
    [MVCSwagResponses(200, 'Matching books', TBook, True)]
    function QueryBooks(
      const [MVCFromBody] Criteria: TBookQuery): TBooks;
  end;

implementation

uses
  System.SysUtils,
  System.IOUtils,
  System.StrUtils,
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

function TBooksController.PatchBook(const ID: Integer): TBook;
var
  lJSON: TJsonObject;
begin
  Result := GetBookByID(ID);
  try
    lJSON := TJsonObject.Parse(Context.Request.Body) as TJsonObject;
    try
      if lJSON.Contains('title') then
        Result.Title := lJSON.S['title'];
      if lJSON.Contains('author') then
        Result.Author := lJSON.S['author'];
      if lJSON.Contains('available') then
        Result.Available := lJSON.B['available'];
    finally
      lJSON.Free;
    end;
  except
    Result.Free;
    raise;
  end;
end;

function TBooksController.GetCover(const ID: Integer): TStream;
var
  lFileName: string;
begin
  lFileName := TPath.Combine(TPath.Combine(AppPath, 'covers'),
    ID.ToString + '.png');
  if not TFile.Exists(lFileName) then
    raise EMVCException.Create(HTTP_STATUS.NotFound,
      'No cover for this book');
  Result := TFileStream.Create(lFileName,
    fmOpenRead or fmShareDenyWrite);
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

function TBooksController.GetShelf: IMVCResponse;
var
  lStatuses: TArray<string>;
  lValue: string;
  lBooks: TBooks;
  lBook: TBook;
  lResult: TBooks;
begin
  lStatuses := [];
  for lValue in Context.Request.QueryParamsMulti['status'] do
    lStatuses := lStatuses + lValue.Split([',']);
  lResult := TBooks.Create(True);
  lBooks := SampleBooks;
  try
    for lBook in lBooks.ToArray do
      if (Length(lStatuses) = 0) or
        (lBook.Available and MatchText('available', lStatuses)) or
        ((not lBook.Available) and MatchText('loaned', lStatuses)) then
        lResult.Add(lBooks.Extract(lBook));
  finally
    lBooks.Free;
  end;
  Result := OkResponse(lResult);
end;

function TBooksController.ImportBooks(
  const Books: TBookImports): IMVCResponse;
var
  lImport: TBookImport;
  lCreated: TBooks;
  lBook: TBook;
begin
  lCreated := TBooks.Create(True);
  for lImport in Books do
  begin
    lBook := TBook.Create;
    lBook.ID := 100 + lCreated.Count;
    lBook.Title := lImport.Title;
    lBook.Author := lImport.Author;
    lBook.Year := lImport.Year;
    lBook.Available := True;
    lCreated.Add(lBook);
  end;
  Result := CreatedResponse('/api/books', lCreated);
end;

function TBooksController.QueryBooks(
  const Criteria: TBookQuery): TBooks;
var
  lBooks: TBooks;
  lBook: TBook;
begin
  Result := TBooks.Create(True);
  lBooks := SampleBooks;
  try
    for lBook in lBooks.ToArray do
      if lBook.Author.ToLower.Contains(Criteria.Author.ToLower) then
        Result.Add(lBooks.Extract(lBook));
  finally
    lBooks.Free;
  end;
end;

end.
