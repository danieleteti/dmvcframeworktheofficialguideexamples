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
  MVCFramework.Serializer.Commons,
  MVCFramework.Swagger.Commons;

type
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

  TBookRequest = record
    Title: string;
    Author: string;
    Year: Integer;
  end;

  TLoanReceipt = record
    BookID: Integer;
    Title: string;
    Borrower: string;
    DueInDays: Integer;
  end;

  [MVCNameCase(ncLowerCase)]
  TBookImport = class
  private
    fTitle: string;
    fAuthor: string;
    fISBN: string;
    fYear: Integer;
    fPublishedOn: TDate;
    fCatalogedAt: TDateTime;
  public
    [MVCSwagMaxLength(200)]
    property Title: string read fTitle write fTitle;
    property Author: string read fAuthor write fAuthor;
    [MVCSwagExample('"9780201616224"')]
    [MVCSwagFormat('isbn13')]
    [MVCSwagPattern('^97[89][0-9]{10}$')]
    property ISBN: string read fISBN write fISBN;
    [MVCSwagExample('1999')]
    [MVCSwagMinimum(1450)]
    [MVCSwagMaximum(2100)]
    property Year: Integer read fYear write fYear;
    property PublishedOn: TDate read fPublishedOn write fPublishedOn;
    property CatalogedAt: TDateTime read fCatalogedAt
      write fCatalogedAt;
  end;

  TBookImports = TObjectList<TBookImport>;

  [MVCNameCase(ncLowerCase)]
  [MVCSwagExampleFromFields]
  TBookPatch = class
  private
    fTitle: string;
    fAuthor: string;
    fAvailable: Boolean;
  public
    property Title: string read fTitle write fTitle;
    property Author: string read fAuthor write fAuthor;
    [MVCSwagExample('false')]
    property Available: Boolean read fAvailable write fAvailable;
  end;

  [MVCNameCase(ncLowerCase)]
  TBookQuery = class
  private
    fAuthor: string;
  public
    property Author: string read fAuthor write fAuthor;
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
