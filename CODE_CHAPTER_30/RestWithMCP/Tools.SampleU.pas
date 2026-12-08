// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Tools.SampleU;

interface

uses
  MVCFramework.MCP.ToolProvider,
  MVCFramework.MCP.Attributes;

type
  TSampleTools = class(TMCPToolProvider)
  public
    [MCPTool('hello', 'Returns a greeting for the given name')]
    function Hello(
      [MCPParam('Who to greet')] const name: string): TMCPToolResult;
  end;

implementation

uses
  MVCFramework.MCP.Server;

function TSampleTools.Hello(const name: string): TMCPToolResult;
begin
  Result := TMCPToolResult.Text('Hello, ' + name + '!');
end;

initialization
  TMCPServer.Instance.RegisterToolProvider(TSampleTools);

end.
