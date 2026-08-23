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

// A unit of work that runs on a background thread and returns
// an Integer. It must not touch shared state directly: results
// come back to the main thread through the Success callback.
function SquareOf(const N: Integer): TMVCAsyncBackgroundTask<Integer>;
begin
  Result :=
    function: Integer
    begin
      Sleep(150 + Random(150)); // simulate I/O or computation
      Result := N * N;
    end;
end;

procedure RunOne(const N: Integer);
begin
  MVCAsync.Run<Integer>(
    // background task
    SquareOf(N),
    // success: runs back on the main thread (safe to print)
    procedure(const TaskResult: Integer)
    begin
      Writeln(Format('  result: %d squared = %d', [N, TaskResult]));
      TInterlocked.Increment(GCompleted);
    end,
    // error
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

    // The success/error callbacks are dispatched via
    // TThread.Synchronize, so a console program must pump the
    // synchronization queue until every task has reported back.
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
