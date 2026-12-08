// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Prompts.LibraryU;

interface

uses
  JsonDataObjects,
  MVCFramework.MCP.PromptProvider,
  MVCFramework.MCP.Attributes;

type
  TLibraryPrompts = class(TMCPPromptProvider)
  public
    [MCPPrompt('newsletter_note',
      'Drafts a short note about a book for the library newsletter')]
    [MCPPromptArg('title', 'The title, or part of the title, of the book',
      TMCPParamPresence.Required)]
    function NewsletterNote(
      const Arguments: TJDOJsonObject): TMCPPromptResult;
  end;

implementation

uses
  System.SysUtils,
  MVCFramework.MCP.Server;

function TLibraryPrompts.NewsletterNote(
  const Arguments: TJDOJsonObject): TMCPPromptResult;
begin
  Result := TMCPPromptResult.Create('Newsletter note about a book',
    [PromptMessage('user',
      'Use the search_books tool to find the book whose title contains "' +
      Arguments.S['title'] + '". Then write a note of about eighty words for ' +
      'the Municipal Library newsletter: who wrote it, when, and why a reader ' +
      'should borrow it this month. Do not invent a book the catalog ' +
      'does not have.')]);
end;

initialization
  TMCPServer.Instance.RegisterPromptProvider(TLibraryPrompts);

end.
