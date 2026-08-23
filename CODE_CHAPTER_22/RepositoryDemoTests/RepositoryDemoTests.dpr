// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program RepositoryDemoTests;

{$APPTYPE CONSOLE}

{$STRONGLINKTYPES ON}

uses
  System.SysUtils,
  DUnitX.Loggers.Console,
  DUnitX.Loggers.Xml.NUnit,
  DUnitX.TestFramework,
  EntitiesU in '..\EntitiesU.pas',
  RepositoryU in '..\RepositoryU.pas',
  Controllers.ProductsU in '..\Controllers.ProductsU.pas',
  MockRepositoryU in 'MockRepositoryU.pas',
  TestProductsControllerU in 'TestProductsControllerU.pas';

var
  lRunner: ITestRunner;
  lLogger: ITestLogger;
  lResults: IRunResults;
begin
  try
    TDUnitX.CheckCommandLine;
    lRunner := TDUnitX.CreateRunner;
    lRunner.UseRTTI := True;
    lRunner.FailsOnNoAsserts := False;
    lLogger := TDUnitXConsoleLogger.Create(True);
    lRunner.AddLogger(lLogger);
    lResults := lRunner.Execute;
    if not lResults.AllPassed then
      System.ExitCode := 1;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
