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
  MVCFramework.Filters,
  MVCFramework.MCP.Types,
  MVCFramework.MCP.Server,
  MVCFramework.MCP.Session,
  MVCFramework.Commons,
  StaffAuthU,
  Controllers.AssistantU;

const
  API_PATH = '/api';

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lStaff: TMVCBearerValidator;
begin
  lStaff := StaffTokens([
    TStaffToken.Create('bruce', dotEnv.Env('staff.token.bruce', ''), ROLE_LIBRARIAN),
    TStaffToken.Create('steve', dotEnv.Env('staff.token.steve', ''), ROLE_VOLUNTEER)]);
  AEngine.Use(BearerAuthHTTPFilter(lStaff, API_PATH));
  AEngine.Use(BearerAuthHTTPFilter(lStaff, MCP_ENDPOINT));
  TMCPServer.Instance.AllowedOrigins :=
    dotEnv.Env('mcp.allowed_origins', '').Split([',']);
  AEngine.Use(AllowedMethodsHTTPFilter([httpPOST, httpDELETE], MCP_ENDPOINT));
  AEngine.Use(AllowedHostHTTPFilter([], MCP_ENDPOINT));

  AEngine.AddController(TAssistantController);
  AEngine.AddController(TMCPSessionController);

  TMCPServer.Instance.ServerName := 'Ch31LibraryApp';
  TMCPServer.Instance.ServerVersion := '1.0.0';
  AEngine.PublishObject(
    function: TObject
    begin
      Result := TMCPServer.Instance.CreatePublishedEndpoint;
    end, MCP_ENDPOINT);
end;

end.
