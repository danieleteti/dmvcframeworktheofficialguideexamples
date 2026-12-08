// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program TipsServer;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.IOUtils,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Logger,
  MVCFramework.Signal,
  MVCFramework.Filters,
  MVCFramework.Server.Intf,
  MVCFramework.Server.Factory,
  TipsControllersU in 'TipsControllersU.pas';

{$R *.res}

procedure ShowDotEnvExpressions;
begin
  for var lKey in ['DATABASE_PORT', 'FULL_NAME', 'LOG_LEVEL', 'FULL_API_URL', 'MAX_ATTEMPTS'] do
    LogI('.env ' + lKey + ' = ' + dotEnv.Env(lKey));
end;

procedure ConfigureEngine(lEngine: TMVCEngine);
begin
  lEngine.AddController(TRootController);
  lEngine.AddController(TTipsController);
  lEngine.AddController(TFinesController);

  lEngine.Use(CORSHTTPFilter(
    'https://app.example.com,https://admin.example.com',
    True  ));

  var lRateLimit := TMVCRateLimitOptions.Default;
  lRateLimit.MaxRequests := 100;
  lRateLimit.WindowSeconds := 60;
  lRateLimit.KeyType := rlkIPAddress;
  lRateLimit.Storage :=
    TMVCInMemoryRateLimitStorage.Create(rlsSlidingWindow);
  lRateLimit.ExcludedPaths := ['/health'];
  lEngine.Use(RateLimitHTTPFilter(lRateLimit));

  lEngine.Use(FileServerBundle('/app',
    TPath.Combine(AppPath, 'www'), fsmSPA));
end;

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
      AConfig[TMVCConfigKey.LoadSystemControllers] := 'false';
      AConfig[TMVCConfigKey.ExposeXPoweredBy] := 'false';
      AConfig[TMVCConfigKey.ExposeServerSignature] := 'true';
      AConfig[TMVCConfigKey.ServerName] := 'AcmeAPI';
    end);
  try
    ConfigureEngine(lEngine);
    lServer := TMVCServerFactory.CreateIndyDirect(lEngine);
    LogI('Tips server on http://localhost:' + aPort.ToString +
      '. Press Ctrl+C to shut down.');
    lServer.RunAndWait(aPort);
    lServer := nil;
  finally
    lEngine.Free;
  end;
end;

begin
  IsMultiThread := True;
  MVCSerializeNulls := True;
  try
    ShowDotEnvExpressions;
    RunServer(8127);
  except
    on E: Exception do
    begin
      LogF(E.ClassName + ': ' + E.Message);
      ExitCode := 1;
    end;
  end;
end.
