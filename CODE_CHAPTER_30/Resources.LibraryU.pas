// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Resources.LibraryU;

interface

uses
  MVCFramework.MCP.ResourceProvider,
  MVCFramework.MCP.Attributes;

type
  TLibraryResources = class(TMCPResourceProvider)
  public
    [MCPResource('library://catalog/authors', 'Authors',
      'Every author in the catalog with the number of books ' +
      'the library holds',
      'text/plain')]
    function GetAuthors(const URI: string): TMCPResourceResult;
  end;

implementation

uses
  FireDAC.Stan.Def,
  FireDAC.Stan.Async,
  FireDAC.DApt,
  FireDAC.Comp.Client,
  MVCFramework.MCP.ToolProvider,
  MVCFramework.MCP.Server,
  ConnectionU;

function TLibraryResources.GetAuthors(const URI: string): TMCPResourceResult;
var
  lConn: TFDConnection;
  lQry: TFDQuery;
begin
  lConn := TFDConnection.Create(nil);
  try
    lConn.ConnectionDefName := CON_DEF_NAME;
    lConn.ResourceOptions.SilentMode := True;
    lQry := TFDQuery.Create(nil);
    try
      lQry.Connection := lConn;
      lQry.Open('SELECT a.full_name AS author, count(b.id) AS books ' +
        'FROM authors a LEFT JOIN books b ON b.author_id = a.id ' +
        'GROUP BY a.full_name ORDER BY a.full_name');
      Result := TMCPResourceResult.Text(URI, MCPDataSetToTable(lQry), 'text/plain');
    finally
      lQry.Free;
    end;
  finally
    lConn.Free;
  end;
end;

initialization
  TMCPServer.Instance.RegisterResourceProvider(TLibraryResources);

end.
