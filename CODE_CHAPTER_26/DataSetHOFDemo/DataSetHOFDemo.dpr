program DataSetHOFDemo;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  Data.DB,
  FireDAC.Comp.Client,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Def,
  FireDAC.DApt,
  MVCFramework.Utils;

function BuildBooks: TFDMemTable;
begin
  Result := TFDMemTable.Create(nil);
  Result.FieldDefs.Add('title', ftString, 40);
  Result.FieldDefs.Add('author', ftString, 30);
  Result.FieldDefs.Add('copies', ftInteger);
  Result.CreateDataSet;

  Result.AppendRecord(['Clean Code', 'Robert Martin', 4]);
  Result.AppendRecord(['The Pragmatic Programmer', 'Hunt & Thomas', 2]);
  Result.AppendRecord(['Refactoring', 'Martin Fowler', 7]);
  Result.AppendRecord(['Domain-Driven Design', 'Eric Evans', 1]);
  Result.AppendRecord(['Patterns of EAA', 'Martin Fowler', 3]);
  Result.First;
end;

procedure ForEachRecordDemo(const Books: TFDMemTable);
var
  lTotalCopies: Integer;
begin
  Writeln('=== ForEachRecord: walk every row ===');
  lTotalCopies := 0;
  Books.First;

  // HigherOrder.ForEachRecord advances the dataset for us and
  // hands each row to the closure. No manual First/Next/Eof loop.
  HigherOrder.ForEachRecord(Books,
    procedure(const Row: TDataSet)
    begin
      Writeln(Format('  %-26s by %-16s (%d)',
        [Row.FieldByName('title').AsString,
         Row.FieldByName('author').AsString,
         Row.FieldByName('copies').AsInteger]));
      Inc(lTotalCopies, Row.FieldByName('copies').AsInteger);
    end);

  Writeln('Total copies across all rows: ', lTotalCopies);
end;

procedure MapFilterDemo(const Books: TFDMemTable);
var
  lTitles: TArray<string>;
  lUpper: TArray<string>;
  lLong: TArray<string>;
  S: string;
begin
  Writeln;
  Writeln('=== Project rows, then Map and Filter the array ===');

  // First project the "title" column into a plain string array,
  // reusing ForEachRecord. ForEachRecord starts from the current
  // row, so rewind to the top before walking again.
  lTitles := [];
  Books.First;
  HigherOrder.ForEachRecord(Books,
    procedure(const Row: TDataSet)
    begin
      lTitles := lTitles + [Row.FieldByName('title').AsString];
    end);

  // Map: transform every title to upper case.
  lUpper := HigherOrder.Map<string>(lTitles,
    function(const Item: string): string
    begin
      Result := UpperCase(Item);
    end);

  Writeln('Mapped to upper case:');
  for S in lUpper do
    Writeln('  ', S);

  // Filter: keep only the long titles.
  lLong := HigherOrder.Filter<string>(lTitles,
    function(const Item: string): Boolean
    begin
      Result := Length(Item) > 12;
    end);

  Writeln('Filtered (title longer than 12 chars):');
  for S in lLong do
    Writeln('  ', S);
end;

begin
  try
    var lBooks := BuildBooks;
    try
      ForEachRecordDemo(lBooks);
      MapFilterDemo(lBooks);
      Writeln;
      Writeln('Done.');
    finally
      lBooks.Free;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
