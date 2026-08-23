// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit EntitiesU;

interface

uses
  System.Generics.Collections,
  MVCFramework.Serializer.Commons;

type
  // A plain class model. The Swagger middleware turns its
  // published properties into an OpenAPI schema.
  [MVCNameCase(ncLowerCase)]
  TBook = class
  private
    fID: Integer;
    fTitle: string;
    fAuthor: string;
    fYear: Integer;
    fAvailable: Boolean;
  public
    property ID: Integer read fID write fID;
    property Title: string read fTitle write fTitle;
    property Author: string read fAuthor write fAuthor;
    property Year: Integer read fYear write fYear;
    property Available: Boolean read fAvailable write fAvailable;
  end;

  TBooks = TObjectList<TBook>;

  // A record used as a request body. Its fields become the
  // schema properties of the documented request.
  TBookRequest = record
    Title: string;
    Author: string;
    Year: Integer;
  end;

  // A record returned as a response. Its fields become the
  // schema properties of the documented 200 response.
  TLoanReceipt = record
    BookID: Integer;
    Title: string;
    Borrower: string;
    DueInDays: Integer;
  end;

function SampleBooks: TBooks;

implementation

function MakeBook(const aID: Integer; const aTitle, aAuthor: string;
  const aYear: Integer; const aAvailable: Boolean): TBook;
begin
  Result := TBook.Create;
  Result.ID := aID;
  Result.Title := aTitle;
  Result.Author := aAuthor;
  Result.Year := aYear;
  Result.Available := aAvailable;
end;

function SampleBooks: TBooks;
begin
  Result := TBooks.Create(True);
  Result.Add(MakeBook(1, 'The Pragmatic Programmer',
    'Andrew Hunt', 1999, True));
  Result.Add(MakeBook(2, 'Clean Code',
    'Robert C. Martin', 2008, False));
  Result.Add(MakeBook(3, 'Refactoring',
    'Martin Fowler', 1999, True));
end;

end.
