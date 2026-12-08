// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program Ch32LibraryDesk;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  MVCFramework,
  MVCFramework.Logger,
  MVCFramework.DotEnv,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  MVCFramework.Container,
  MVCFramework.Server.Intf,
  MVCFramework.Server.Factory,
  BootConfigU in 'BootConfigU.pas',
  ConnectionU in 'ConnectionU.pas',
  TriageU in 'TriageU.pas',
  DecisionClientU in 'DecisionClientU.pas',
  RequestsStoreU in 'RequestsStoreU.pas',
  Controllers.RequestsU in 'Controllers.RequestsU.pas',
  EngineConfigU in 'EngineConfigU.pas';

{$R *.res}

procedure RunServer(APort: Integer);
var
  lEngine: TMVCEngine;
  lServer: IMVCServer;
begin
  lEngine := TMVCEngine.Create(
    procedure(AConfig: TMVCConfig)
    begin
      AConfig[TMVCConfigKey.DefaultContentType] := TMVCMediaType.APPLICATION_JSON;
      AConfig[TMVCConfigKey.DefaultContentCharset] := TMVCConstants.DEFAULT_CONTENT_CHARSET;
      AConfig[TMVCConfigKey.ExposeServerSignature] := 'false';
      AConfig[TMVCConfigKey.ExposeXPoweredBy] := 'false';
    end);
  try
    ConfigureEngine(lEngine);
    lServer := TMVCServerFactory.CreateIndyDirect(lEngine);
    LogI('Ch32LibraryDesk on http://localhost:' + APort.ToString +
      ' (Indy Direct). Press Ctrl+C to shut down.');
    lServer.RunAndWait(APort, 'localhost');
    lServer := nil;
  finally
    lEngine.Free;
  end;
end;

begin
  IsMultiThread := True;
  MVCSerializeNulls := True;
  Boot('Ch32LibraryDesk', True);
  try
    CreatePostgresConnectionDef;
    TRequestsStore.EnsureSchema;
    RegisterDecisionClient(DefaultMVCServiceContainer);
    DefaultMVCServiceContainer.Build;
    RunServer(dotEnv.Env('dmvc.server.port', 9331));
  except
    on E: Exception do
    begin
      LogF(E.ClassName + ': ' + E.Message);
      ExitCode := 1;
    end;
  end;
end.
