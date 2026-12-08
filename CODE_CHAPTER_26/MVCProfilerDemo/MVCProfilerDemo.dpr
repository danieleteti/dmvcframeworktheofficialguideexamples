program MVCProfilerDemo;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  MVCFramework.Logger;

procedure DoQuickWork;
begin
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
    Profiler.ProfileLogger := Log;

    Profiler.WarningThreshold := 150;

    Writeln('Running a profiled request, full trace...');
    HandleRequest;
    Sleep(500);

    Profiler.LogsOnlyIfOverThreshold := True;
    Writeln('Running it again, only the slow blocks...');
    HandleRequest;

    Sleep(500);
    ReleaseGlobalLogger;
    Writeln('Done.');
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
