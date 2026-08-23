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
  Data.DB;

type
  [MVCPath('/api/books')]
  TBooksController = class(TMVCController)
  public
    // List: a functional action that returns a TDataSet.
    // DMVCFramework serializes every row, keeping the
    // snake_case field names coming from PostgreSQL.
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetBooks: TDataSet;

    // Read one: ObjectDict + dstSingleRecord wraps a single
    // row inside a "data" envelope.
    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetBookByID(const ID: Integer): IMVCObjectDictionary;

    // CSV export of the same collection, tied back to the
    // Renders chapter. Uses TDataSetHelper.AsCSV.
    [MVCPath('/csv')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_CSV)]
    procedure ExportBooksAsCSV;

    // Higher-order functions (Filter / Map / Reduce) over a
    // dataset, shaping the result before returning it.
    [MVCPath('/stats')]
    [MVCHTTPMethod([httpGET])]
    function GetBooksStats: IMVCObjectDictionary;

    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    procedure CreateBook;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    function UpdateBook(const ID: Integer): IMVCResponse;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpDELETE])]
    function DeleteBook(const ID: Integer): IMVCResponse;
  end;

implementation

uses
  System.SysUtils,
  System.Classes,
  System.Math,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  JsonDataObjects,
  MVCFramework.Logger,
  MVCFramework.DataSet.Utils,
  ConnectionU;

{ TBooksController }

function TBooksController.GetBooks: TDataSet;
var
  lQry: TFDQuery;
begin
  // The query owns its connection. DMVCFramework auto-serializes
  // and auto-frees the returned dataset, releasing the connection
  // with it. Field names stay snake_case, exactly as the columns.
  lQry := NewLibraryQuery;
  try
    lQry.Open('SELECT id, author_id, title, pub_year ' +
      'FROM books ORDER BY title');
  except
    // Until Result is assigned the framework knows nothing about the
    // query, so a failing Open would leak it and its connection.
    lQry.Free;
    raise;
  end;
  Result := lQry;
end;

function TBooksController.GetBookByID(
  const ID: Integer): IMVCObjectDictionary;
var
  lQry: TFDQuery;
begin
  lQry := NewLibraryQuery;
  try
    lQry.Open('SELECT id, author_id, title, pub_year ' +
      'FROM books WHERE id = :id', [ID]);
    if lQry.Eof then
      raise EMVCException.Create(HTTP_STATUS.NotFound,
        'Book not found');
  except
    lQry.Free;
    raise;
  end;
  // ObjectDict owns the dataset and frees it after serialization,
  // taking the connection (a child component) down with it.
  Result := ObjectDict()
    .Add('data', lQry, nil, dstSingleRecord);
end;

procedure TBooksController.ExportBooksAsCSV;
var
  lConn: TFDConnection;
  lQry: TFDQuery;
begin
  lConn := CreateLibraryConnection;
  try
    lQry := TFDQuery.Create(nil);
    try
      lQry.Connection := lConn;
      lQry.Open('SELECT id, author_id, title, pub_year ' +
        'FROM books ORDER BY title');
      // TDataSetHelper turns the whole dataset into CSV text
      // honoring the chosen export preset (Default, Excel,
      // RFC4180).
      ContentType := TMVCMediaType.TEXT_CSV;
      Render(lQry.AsCSV(TMVCCSVExportSettings.Default));
    finally
      lQry.Free;
    end;
  finally
    lConn.Free;
  end;
end;

function TBooksController.GetBooksStats: IMVCObjectDictionary;
var
  lQry: TFDQuery;
  lYears: TList<Integer>;
  lModern: TList<Integer>;
  lYear, lSum, lCount: Integer;
begin
  // None of these three objects is the response: this action returns an
  // interface. ToFree hands them to the controller's per-action free list,
  // which the framework drains in a finally whether the action returns
  // normally or raises. That is what replaces the try/finally nest.
  lQry := ToFree<TFDQuery>(NewLibraryQuery);
  lQry.Open('SELECT pub_year FROM books ' +
    'WHERE pub_year IS NOT NULL');

  lYears := TList<Integer>.Create;
  lModern := TList<Integer>.Create;
  ToFree(lYears);
  ToFree(lModern);

  // 1) Map: pull each publication year out of the dataset
  //    into a plain list of integers.
  while not lQry.Eof do
  begin
    lYears.Add(lQry.FieldByName('pub_year').AsInteger);
    lQry.Next;
  end;

  // 2) Filter: keep only the books published from 1800 on.
  for lYear in lYears do
    if lYear >= 1800 then
      lModern.Add(lYear);

  // 3) Reduce: fold the modern years into a sum, then
  //    compute the average on the server side.
  lSum := 0;
  lCount := lModern.Count;
  for lYear in lModern do
    lSum := lSum + lYear;

  // ObjectDict() and NOT ObjectDict(False): the JSON object built here
  // belongs to nobody else, so the dictionary has to own and free it.
  Result := ObjectDict()
    .Add('data', StrToJSONObject(Format(
      '{"total_books": %d, "books_since_1800": %d, ' +
      '"average_year_since_1800": %d}',
      [lYears.Count, lCount,
       lSum div Max(1, lCount)])));
end;

procedure TBooksController.CreateBook;
var
  lConn: TFDConnection;
  lQry: TFDQuery;
  lJSON: TJsonObject;
  lNewID: Integer;
begin
  lJSON := StrToJSONObject(Context.Request.Body);
  try
    lConn := CreateLibraryConnection;
    try
      lQry := TFDQuery.Create(nil);
      try
        lQry.Connection := lConn;
        lQry.SQL.Text :=
          'INSERT INTO books (author_id, title, pub_year) ' +
          'VALUES (:author_id, :title, :pub_year) ' +
          'RETURNING id';
        lQry.ParamByName('author_id').AsInteger :=
          lJSON.I['author_id'];
        lQry.ParamByName('title').AsString := lJSON.S['title'];
        lQry.ParamByName('pub_year').AsInteger :=
          lJSON.I['pub_year'];
        lQry.OpenOrExecute;
        lNewID := lQry.FieldByName('id').AsInteger;
        Render201Created('/api/books/' + lNewID.ToString,
          'Book created');
      finally
        lQry.Free;
      end;
    finally
      lConn.Free;
    end;
  finally
    lJSON.Free;
  end;
end;

function TBooksController.UpdateBook(
  const ID: Integer): IMVCResponse;
var
  lConn: TFDConnection;
  lQry: TFDQuery;
  lJSON: TJsonObject;
begin
  lJSON := StrToJSONObject(Context.Request.Body);
  try
    lConn := CreateLibraryConnection;
    try
      lQry := TFDQuery.Create(nil);
      try
        lQry.Connection := lConn;
        lQry.SQL.Text :=
          'UPDATE books SET author_id = :author_id, ' +
          'title = :title, pub_year = :pub_year ' +
          'WHERE id = :id';
        lQry.ParamByName('author_id').AsInteger :=
          lJSON.I['author_id'];
        lQry.ParamByName('title').AsString := lJSON.S['title'];
        lQry.ParamByName('pub_year').AsInteger :=
          lJSON.I['pub_year'];
        lQry.ParamByName('id').AsInteger := ID;
        lQry.ExecSQL;
        if lQry.RowsAffected = 0 then
          Exit(NotFoundResponse('Book not found'));
        Result := NoContentResponse();
      finally
        lQry.Free;
      end;
    finally
      lConn.Free;
    end;
  finally
    lJSON.Free;
  end;
end;

function TBooksController.DeleteBook(
  const ID: Integer): IMVCResponse;
var
  lConn: TFDConnection;
  lQry: TFDQuery;
begin
  lConn := CreateLibraryConnection;
  try
    lQry := TFDQuery.Create(nil);
    try
      lQry.Connection := lConn;
      lQry.SQL.Text := 'DELETE FROM books WHERE id = :id';
      lQry.ParamByName('id').AsInteger := ID;
      lQry.ExecSQL;
      if lQry.RowsAffected = 0 then
        Exit(NotFoundResponse('Book not found'));
      Result := NoContentResponse();
    finally
      lQry.Free;
    end;
  finally
    lConn.Free;
  end;
end;

end.
