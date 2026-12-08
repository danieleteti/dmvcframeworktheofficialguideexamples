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
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetBooks: TDataSet;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetBookByID(const ID: Integer): IMVCObjectDictionary;

    [MVCPath('/csv')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_CSV)]
    procedure ExportBooksAsCSV;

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

function TBooksController.GetBooks: TDataSet;
var
  lQry: TFDQuery;
begin
  lQry := NewLibraryQuery;
  try
    lQry.Open('SELECT id, author_id, title, pub_year ' +
      'FROM books ORDER BY title');
  except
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
  lQry := ToFree<TFDQuery>(NewLibraryQuery);
  lQry.Open('SELECT pub_year FROM books ' +
    'WHERE pub_year IS NOT NULL');

  lYears := TList<Integer>.Create;
  lModern := TList<Integer>.Create;
  ToFree(lYears);
  ToFree(lModern);

  while not lQry.Eof do
  begin
    lYears.Add(lQry.FieldByName('pub_year').AsInteger);
    lQry.Next;
  end;

  for lYear in lYears do
    if lYear >= 1800 then
      lModern.Add(lYear);

  lSum := 0;
  lCount := lModern.Count;
  for lYear in lModern do
    lSum := lSum + lYear;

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
