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
  MVCFramework.OpenAPI3,
  MVCFramework.Middleware.OpenAPI3,
  EntitiesU in 'EntitiesU.pas',
  ConnectionU in 'ConnectionU.pas',
  BootConfigU in 'BootConfigU.pas',
  AuthU in 'AuthU.pas',
  ServicesU in 'ServicesU.pas',
  RoutesU in 'RoutesU.pas';

{$R *.res}

procedure RegisterServices;
begin
  // Register the services the handlers inject by interface. A per-request
  // singleton is the right default for anything that touches the database.
  DefaultMVCServiceContainer.RegisterType(
    TStatsService, IStatsService, TRegistrationType.SingletonPerRequest);
  DefaultMVCServiceContainer.Build;
end;

// An engine-wide HTTP filter (the transport tier). Unlike endpoint filters,
// which only wrap matched lambda routes, an HTTP filter wraps the ENTIRE
// dispatch: it runs before routing, sees every request (matched route or 404),
// can short-circuit before any route is tried, and can transform the response
// on the way out. Here we time the whole round trip and stamp two headers on
// every response. Wired with LEngine.UseHTTPFilter.
function RequestIdFilter: TMVCHTTPFilter;
begin
  Result := procedure(const AContext: TWebContext;
                      const ANext: TMVCHTTPFilterNext)
    var
      lReqId: string;
      lSW: TStopwatch;
    begin
      lReqId := TGUID.NewGuid.ToString.Trim(['{', '}']);
      lSW := TStopwatch.StartNew;
      ANext();  // run the rest of the chain, the router and the matched route
      // Everything below runs AFTER the route produced its response, so the
      // headers land on whatever came back, a 200 or a 404 alike.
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
      // The HTML route under .AsWeb renders TemplatePro views from here.
      Config[TMVCConfigKey.ViewPath] := 'templates';
      Config[TMVCConfigKey.DefaultViewFileExtension] := 'html';
      Config[TMVCConfigKey.ViewCache] := 'false';
    end);
  try
    LEngine.SetViewEngine(TMVCTemplateProViewEngine);

    // The OpenAPI 3.1 emitter is a classic middleware. It must be added
    // BEFORE the first Root/Prefix call: the minimal-API dispatcher
    // short-circuits matched routes, so a middleware added after it would
    // never see /openapi.json.
    LOAInfo.Title := 'Municipal Library Minimal API';
    LOAInfo.Version := '1.0';
    LOAInfo.Description := 'The Municipal Library, exposed as lambda routes.';
    LOAInfo.ContactName := 'DMVCFramework';
    LOAInfo.ContactUrl := 'https://github.com/danieleteti/delphimvcframework';
    LOAInfo.LicenseName := 'Apache-2.0';
    LEngine.AddMiddleware(TMVCOpenAPI3Middleware.Create(LEngine, LOAInfo));

    // Engine-wide transport filter: stamps X-Request-Id / X-Response-Time-ms
    // on every response, before routing even begins. Chainable.
    LEngine.UseHTTPFilter(RequestIdFilter());

    // Wire every lambda route off the engine's root group.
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
  Boot; // dotEnv + logger; before any LogI call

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
