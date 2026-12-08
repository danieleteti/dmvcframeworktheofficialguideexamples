// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program Ch29MinimalAPI;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Diagnostics,
  MVCFramework,
  MVCFramework.Logger,
  MVCFramework.DotEnv,
  MVCFramework.Commons,
  MVCFramework.Container,
  MVCFramework.Server.Intf,
  MVCFramework.Server.Factory,
  MVCFramework.View.Renderers.TemplatePro,
  MVCFramework.MinimalAPI,
  MVCFramework.Filters,
  MVCFramework.OpenAPI3,
  MVCFramework.Filters.OpenAPI,
  EntitiesU in 'EntitiesU.pas',
  ConnectionU in 'ConnectionU.pas',
  BootConfigU in 'BootConfigU.pas',
  AuthU in 'AuthU.pas',
  ServicesU in 'ServicesU.pas',
  RoutesU in 'RoutesU.pas';

{$R *.res}

procedure RegisterServices;
begin
  DefaultMVCServiceContainer.RegisterType(
    TStatsService, IStatsService, TRegistrationType.SingletonPerRequest);
  DefaultMVCServiceContainer.Build;
end;

function RequestIdHTTPFilter: TMVCHTTPFilter;
begin
  Result := procedure(const AContext: TWebContext;
                      const ANext: TMVCHTTPFilterNext)
    var
      lReqId: string;
      lSW: TStopwatch;
    begin
      lReqId := TGUID.NewGuid.ToString.Trim(['{', '}']);
      lSW := TStopwatch.StartNew;
      ANext();
      AContext.Response.SetCustomHeader('X-Request-Id', lReqId);
      AContext.Response.SetCustomHeader('X-Response-Time-ms',
        lSW.ElapsedMilliseconds.ToString);
    end;
end;

procedure RunServer(APort: Integer);
var
  LEngine: TMVCEngine;
  LServer: IMVCServer;
  LOAInfo: TMVCOpenAPIInfo;
begin
  LEngine := TMVCEngine.Create(
    procedure(Config: TMVCConfig)
    begin
      Config[TMVCConfigKey.DefaultContentType] :=
        TMVCMediaType.APPLICATION_JSON;
      Config[TMVCConfigKey.ViewPath] := 'templates';
      Config[TMVCConfigKey.DefaultViewFileExtension] := 'html';
      Config[TMVCConfigKey.ViewCache] := 'false';
    end);
  try
    LEngine.SetViewEngine(TMVCTemplateProViewEngine);

    LOAInfo.Title := 'Municipal Library Minimal API';
    LOAInfo.Version := '1.0';
    LOAInfo.Description := 'The Municipal Library, exposed as lambda routes.';
    LOAInfo.ContactName := 'DMVCFramework';
    LOAInfo.ContactUrl := 'https://github.com/danieleteti/delphimvcframework';
    LOAInfo.LicenseName := 'Apache-2.0';
    LEngine.Use(OpenAPIHTTPFilter(LEngine, LOAInfo));

    LEngine
      .Use(IPBlockHTTPFilter(['203.0.113.7']))
      .Use(RequestIdHTTPFilter());

    ConfigureGuards(LEngine);

    ConfigureRoutes(LEngine.Root);

    LServer := TMVCServerFactory.CreateIndyDirect(LEngine);
    LogI('Starting on http://localhost:' + APort.ToString +
      ' (Indy Direct). Press Ctrl+C to shut down.');
    LServer.RunAndWait(APort);
    LServer := nil;
  finally
    LEngine.Free;
  end;
end;

begin
  IsMultiThread := True;
  MVCSerializeNulls := True;
  Boot;

  LogI('** DMVCFramework Minimal API ** build ' + DMVCFRAMEWORK_VERSION);
  try
    CreatePostgresConnectionDef;
    RegisterServices;
    RunServer(dotEnv.Env('dmvc.server.port', 8027));
  except
    on E: Exception do
      LogF(E.ClassName + ': ' + E.Message);
  end;
end.
