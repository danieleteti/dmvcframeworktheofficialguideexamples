program BloomFilterDemo;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  System.Diagnostics,
  MVCFramework.BloomFilter;

procedure DemoBasic;
var
  lFilter: TMVCBloomFilter;
begin
  Writeln('=== Basic membership ===');

  lFilter := TMVCBloomFilter.Create(1000, 3);
  try
    Write('Before adding, "peter@x.com" present? ');
    Writeln(BoolToStr(lFilter.MightContain('peter@x.com'), True));

    lFilter.Add('peter@x.com');
    Writeln('Added "peter@x.com".');

    Write('Now "peter@x.com" present? ');
    Writeln(BoolToStr(lFilter.MightContain('peter@x.com'), True));

    Write('And "scott@x.com" (never added)? ');
    Writeln(BoolToStr(lFilter.MightContain('scott@x.com'), True));
  finally
    lFilter.Free;
  end;
end;

procedure DemoOptimalAndMemory;
var
  lManual, lOptimal: TMVCBloomFilter;
begin
  Writeln;
  Writeln('=== Optimal sizing for 1000 items, 1% target ===');

  lManual := TMVCBloomFilter.Create(5000, 3);
  try
    Writeln(Format('Manual : %d bits, %d hashes, %d bytes',
      [lManual.BitCount, lManual.HashFunctions, lManual.GetMemoryUsage]));

    lOptimal := TMVCBloomFilter.CreateOptimal(1000, 0.01);
    try
      Writeln(Format('Optimal: %d bits, %d hashes, %d bytes',
        [lOptimal.BitCount, lOptimal.HashFunctions,
         lOptimal.GetMemoryUsage]));
    finally
      lOptimal.Free;
    end;
  finally
    lManual.Free;
  end;
end;

procedure DemoNoFalseNegatives;
var
  lFilter: TMVCBloomFilter;
  lAllFound: Boolean;
  I: Integer;
begin
  Writeln;
  Writeln('=== No false negatives (1000 items) ===');

  lFilter := TMVCBloomFilter.CreateOptimal(1000, 0.01);
  try
    for I := 0 to 999 do
      lFilter.Add(Format('user%d@company.com', [I]));

    lAllFound := True;
    for I := 0 to 999 do
      if not lFilter.MightContain(Format('user%d@company.com', [I])) then
        lAllFound := False;

    Writeln('All 1000 inserted items reported present: ',
      BoolToStr(lAllFound, True));
    Writeln(Format('Estimated false positive rate: %.2f%%',
      [lFilter.GetEstimatedFalsePositiveRate * 100],
      TFormatSettings.Invariant));
  finally
    lFilter.Free;
  end;
end;

procedure DemoFalsePositives;
var
  lFilter: TMVCBloomFilter;
  lFalse, I: Integer;
begin
  Writeln;
  Writeln('=== False positives on never-added items ===');

  lFilter := TMVCBloomFilter.CreateOptimal(500, 0.05);
  try
    for I := 0 to 499 do
      lFilter.Add(Format('in_%d@test.com', [I]));

    lFalse := 0;
    for I := 0 to 499 do
      if lFilter.MightContain(Format('out_%d@test.com', [I])) then
        Inc(lFalse);

    Writeln(Format('Target 5%%. Actual false positives: %d/500 (%.1f%%)',
      [lFalse, lFalse / 500 * 100], TFormatSettings.Invariant));
  finally
    lFilter.Free;
  end;
end;

begin
  try
    DemoBasic;
    DemoOptimalAndMemory;
    DemoNoFalseNegatives;
    DemoFalsePositives;
    Writeln;
    Writeln('Done.');
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
