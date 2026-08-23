program MVCProfilerDemo;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  MVCFramework.Logger;

procedure DoQuickWork;
begin
  // A nested profiled block. The "var lProf := Profiler.Start(...)"
  // idiom starts a stopwatch; when lProf leaves scope its Finalize
  // operator stops the watch and logs the elapsed time.
  begin
    var lProf := Profiler.Start('DoQuickWork');
    Sleep(40);
  end;
end;

procedure DoSlowWork;
begin
  begin
    var lProf := Profiler.Start('DoSlowWork');
    Sleep(120);
    DoQuickWork;
  end;
end;

procedure HandleRequest;
begin
  begin
    var lProf := Profiler.Start('HandleRequest');
    DoSlowWork;
    DoQuickWork;
  end;
end;

begin
  try
    // Wiring: tell the profiler where to send its timings.
    // Any ILogWriter works; here we use the default console logger.
    // Setting it to nil disables profiling with zero overhead.
    Profiler.ProfileLogger := Log;

    // By default the profiler only logs blocks slower than
    // WarningThreshold (1000 ms). Lower it so every block prints.
    Profiler.WarningThreshold := 0;

    Writeln('Running a profiled request...');
    Writeln;
    HandleRequest;

    // The logger writes on its own thread, so give it a moment
    // and then flush before the program exits.
    Sleep(500);
    ReleaseGlobalLogger;
    Writeln;
    Writeln('Done.');
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
