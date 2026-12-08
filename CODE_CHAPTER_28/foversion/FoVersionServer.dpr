// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program FoVersionServer;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Logger,
  MVCFramework.Signal,
  MVCFramework.Server.Intf,
  MVCFramework.Server.Factory,
  MVCFramework.Filters.ActiveRecord,
  MVCFramework.SQLGenerators.Sqlite,
  Controllers.CustomersU in 'Controllers.CustomersU.pas',
  EntitiesU in 'EntitiesU.pas',
  ConnectionU in 'ConnectionU.pas';

{$R *.res}

procedure RunServer(aPort: Integer);
var
  lEngine: TMVCEngine;
  lServer: IMVCServer;
begin
  lEngine := TMVCEngine.Create(
    procedure(AConfig: TMVCConfig)
    begin
      AConfig[TMVCConfigKey.DefaultContentType] :=
        TMVCConstants.DEFAULT_CONTENT_TYPE;
      AConfig[TMVCConfigKey.ExposeServerSignature] := 'false';
    end);
  try
    lEngine.AddController(TCustomersController);
    lEngine.Use(ActiveRecordHTTPFilter(CON_DEF_NAME, ''));
    lServer := TMVCServerFactory.CreateIndyDirect(lEngine);
    LogI('foVersion demo on http://localhost:' + aPort.ToString);
    lServer.RunAndWait(aPort);
    lServer := nil;
  finally
    lEngine.Free;
  end;
end;

begin
  IsMultiThread := True;
  try
    BootstrapDatabase;
    RunServer(8126);
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
