// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Resources.SampleU;

interface

uses
  MVCFramework.MCP.ResourceProvider,
  MVCFramework.MCP.Attributes;

type
  TSampleResources = class(TMCPResourceProvider)
  public
    [MCPResource('info://Ch30RestWithMCP/about', 'About',
      'What this server is', 'text/plain')]
    function GetAbout(const URI: string): TMCPResourceResult;
  end;

implementation

uses
  MVCFramework.MCP.Server;

function TSampleResources.GetAbout(const URI: string): TMCPResourceResult;
begin
  Result := TMCPResourceResult.Text(URI, 'Ch30RestWithMCP, an MCP server built with DMVCFramework', 'text/plain');
end;

initialization
  TMCPServer.Instance.RegisterResourceProvider(TSampleResources);

end.
