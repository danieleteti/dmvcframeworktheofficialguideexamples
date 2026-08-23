// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program IntegrationTests;

{$APPTYPE CONSOLE}
{$STRONGLINKTYPES ON}

uses
  System.SysUtils,
  DUnitX.TestFramework,
  DUnitX.Loggers.Console,
  SampleEntitiesU in '..\server\SampleEntitiesU.pas',
  SampleControllerU in '..\server\SampleControllerU.pas',
  SampleUploadControllerU in '..\server\SampleUploadControllerU.pas',
  SampleSSEControllerU in '..\server\SampleSSEControllerU.pas',
  SampleAuthU in '..\server\SampleAuthU.pas',
  SampleEngineConfigU in '..\server\SampleEngineConfigU.pas',
  ClientTestsU in 'ClientTestsU.pas';

{$R *.res}

var
  Runner: ITestRunner;
  Results: IRunResults;
  Logger: ITestLogger;
begin
  IsMultiThread := True;
  try
    TDUnitX.CheckCommandLine;
    Runner := TDUnitX.CreateRunner;
    Runner.UseRTTI := True;
    Logger := TDUnitXConsoleLogger.Create(True);
    Runner.AddLogger(Logger);
    Runner.FailsOnNoAsserts := True;

    Results := Runner.Execute;
    if not Results.AllPassed then
      System.ExitCode := 1;
  except
    on E: Exception do
    begin
      System.Writeln(E.ClassName, ': ', E.Message);
      System.ExitCode := 2;
    end;
  end;
end.
