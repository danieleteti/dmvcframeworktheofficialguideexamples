// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Tools.LibraryU;

interface

uses
  MVCFramework.MCP.ToolProvider,
  MVCFramework.MCP.Attributes;

type
  TLibraryTools = class(TMCPToolProvider)
  public
    [MCPTool('search_books', 'Searches the library catalog for books ' +
      'whose title or author name contains the given text. Returns id, ' +
      'title, author and publication year, one book per row, at most 20 rows.')]
    [MCPReadOnly]
    function SearchBooks(
      [MCPParam('Text to look for in the title or in the author name')]
      const text: string): TMCPToolResult;

    [MCPTool('whoami',
      'Tells who is calling this server and over which transport')]
    [MCPReadOnly]
    function WhoAmI: TMCPToolResult;
  end;

implementation

uses
  System.SysUtils,
  Data.DB,
  FireDAC.Stan.Def,
  FireDAC.Stan.Async,
  FireDAC.DApt,
  FireDAC.Comp.Client,
  MVCFramework.MCP.Server,
  ConnectionU;

const
  SQL_SEARCH_BOOKS =
    'SELECT b.id, b.title, a.full_name AS author, b.pub_year ' +
    'FROM books b JOIN authors a ON a.id = b.author_id ' +
    'WHERE b.title ILIKE :pattern OR a.full_name ILIKE :pattern ' +
    'ORDER BY b.title LIMIT 20';

function TLibraryTools.SearchBooks(const text: string): TMCPToolResult;
var
  lConn: TFDConnection;
  lQry: TFDQuery;
begin
  if text.Trim.IsEmpty then
    Exit(TMCPToolResult.Error('Give me at least one character to search for'));
  lConn := TFDConnection.Create(nil);
  try
    lConn.ConnectionDefName := CON_DEF_NAME;
    lConn.ResourceOptions.SilentMode := True;
    lQry := TFDQuery.Create(nil);
    try
      lQry.Connection := lConn;
      lQry.Open(SQL_SEARCH_BOOKS, ['%' + text.Trim + '%']);
      if lQry.IsEmpty then
        Result := TMCPToolResult.Text(
          'No book in the catalog matches "' + text.Trim + '"')
      else
        Result := TMCPToolResult.FromDataSet(lQry, TMCPDataSetFormat.Table);
    finally
      lQry.Free;
    end;
  finally
    lConn.Free;
  end;
end;

function TLibraryTools.WhoAmI: TMCPToolResult;
begin
  if HasContext then
    Result := TMCPToolResult.Text('HTTP caller: ' + Context.LoggedUser.UserName)
  else
    Result := TMCPToolResult.Text('stdio: the client that started this process');
end;

initialization
  TMCPServer.Instance.RegisterToolProvider(TLibraryTools);

end.
