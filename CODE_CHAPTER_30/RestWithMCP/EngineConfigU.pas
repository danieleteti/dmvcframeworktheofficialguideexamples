// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit EngineConfigU;

interface

uses
  MVCFramework;

procedure ConfigureEngine(AEngine: TMVCEngine);

implementation

uses
  System.SysUtils,
  System.IOUtils,
  Controllers.HomeU,
  MVCFramework.Filters,
  System.Generics.Collections,
  MVCFramework.MCP.Types,
  MVCFramework.MCP.Server,
  MVCFramework.MCP.Bridge,
  MVCFramework.Commons,
  MVCFramework.Logger;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  if dotEnv.Env('mcp.auth.token', '').Trim.IsEmpty then
    raise Exception.Create('mcp.auth.token is empty: set it in .env, the /mcp endpoint needs a bearer token');
  AEngine.Use(BearerAuthHTTPFilter(
    StaticBearerTokens([TPair<string, string>.Create('Ch30RestWithMCP', dotEnv.Env('mcp.auth.token', ''))]),
    MCP_ENDPOINT));
  TMCPServer.Instance.AllowedOrigins := dotEnv.Env('mcp.allowed_origins', '').Split([',']);
  AEngine.Use(AllowedMethodsHTTPFilter([httpPOST, httpDELETE], MCP_ENDPOINT));

  AEngine.AddController(THomeController);
  AEngine.AddController(TMCPSessionController);

  TMCPServer.Instance.ServerName := 'Ch30RestWithMCP';
  TMCPServer.Instance.ServerVersion := '1.0.0';
  AEngine.PublishObject(
    function: TObject
    begin
      Result := TMCPServer.Instance.CreatePublishedEndpoint;
    end, '/mcp');

  TMCPServer.Instance.RegisterFromEngine(AEngine,
    'http://localhost:' + dotEnv.Env('dmvc.server.port', '8080'),
    TMCPBridgeOptions.Create.ExcludeMethods([httpDELETE]));
end;

end.
