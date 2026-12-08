program MVCAsyncDemo;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  System.Classes,
  System.SyncObjs,
  System.Diagnostics,
  MVCFramework.AsyncTask;

var
  GCompleted: Integer = 0;

function SquareOf(const N: Integer): TMVCAsyncBackgroundTask<Integer>;
begin
  Result :=
    function: Integer
    begin
      Sleep(150 + Random(150));
      Result := N * N;
    end;
end;

procedure RunOne(const N: Integer);
begin
  MVCAsync.Run<Integer>(
    SquareOf(N),
    procedure(const TaskResult: Integer)
    begin
      Writeln(Format('  result: %d squared = %d', [N, TaskResult]));
      TInterlocked.Increment(GCompleted);
    end,
    procedure(const E: Exception)
    begin
      Writeln('  error: ', E.Message);
      TInterlocked.Increment(GCompleted);
    end);
end;

begin
  try
    Randomize;
    Writeln('Launching 5 tasks off the main thread...');
    var lSW := TStopwatch.StartNew;

    for var I := 1 to 5 do
      RunOne(I);

    Writeln('All 5 launched immediately, main thread is free.');
    Writeln('Collecting results as they arrive:');

    while GCompleted < 5 do
      CheckSynchronize(100);

    lSW.Stop;
    Writeln(Format('All 5 results collected in %d ms ' +
      '(they ran in parallel).', [lSW.ElapsedMilliseconds]));
    Writeln('Done.');
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
