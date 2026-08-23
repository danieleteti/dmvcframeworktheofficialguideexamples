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
  MVCFramework.Middleware.ActiveRecord,
  MVCFramework.SQLGenerators.Sqlite,
  Controllers.CustomersU in 'Controllers.CustomersU.pas',
  EntitiesU in 'EntitiesU.pas',
  ConnectionU in 'ConnectionU.pas';

{$R *.res}

procedure RunServer(aPort: Integer);
var
  LEngine: TMVCEngine;
  LServer: IMVCServer;
begin
  LEngine := TMVCEngine.Create(
    procedure(Config: TMVCConfig)
    begin
      Config[TMVCConfigKey.DefaultContentType] :=
        TMVCConstants.DEFAULT_CONTENT_TYPE;
      Config[TMVCConfigKey.ExposeServerSignature] := 'false';
    end);
  try
    LEngine.AddController(TCustomersController);
    // One per-request connection bound to the SQLite def we registered
    // at startup. The middleware opens it before each action and frees
    // it after, so controllers just call TMVCActiveRecord.
    LEngine.AddMiddleware(
      TMVCActiveRecordMiddleware.Create(CON_DEF_NAME));
    LServer := TMVCServerFactory.CreateIndyDirect(LEngine);
    LogI('foVersion demo on http://localhost:' + aPort.ToString);
    LServer.RunAndWait(aPort);
    LServer := nil;
  finally
    LEngine.Free;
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
