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
  TLibraryAssistantTools = class(TMCPToolProvider)
  private
    function CallerName: string;
    function CallerMayDraft: Boolean;
    procedure Audit(const ATool, AArguments: string);
  public
    [MCPTool('overdue_lendings', 'Lists the loans that are more than 30 days ' +
      'old and not returned yet: lending_id, patron, title, since, days_out ' +
      'and the staff note on the patron, one loan per row.')]
    [MCPReadOnly]
    function OverdueLendings: TMCPToolResult;

    [MCPTool('draft_reminder', 'Saves a DRAFT reminder for one overdue loan, ' +
      'addressed to the patron of that loan. Nothing is sent: a librarian ' +
      'reads and approves every draft. One waiting draft per loan.')]
    function DraftReminder(
      [MCPParam('The lending_id of the overdue loan')] const lending_id: Integer;
      [MCPParam('The text of the reminder, at most 600 characters')]
      const message: string): TMCPToolResult;

    [MCPTool('save_report', 'Saves a text report for the staff in the ' +
      'reports folder of the server. Call it last, when the text is written: ' +
      'an empty content is refused. file_name is a bare name such as ' +
      'overdue.md (letters, digits, "-", "_", ending in .md or .txt).')]
    function SaveReport(
      [MCPParam('A bare file name, such as overdue-2026-12-06.md')]
      const file_name: string;
      [MCPParam('The text of the report')] const content: string): TMCPToolResult;
  end;

implementation

uses
  System.SysUtils,
  Data.DB,
  FireDAC.Comp.Client,
  MVCFramework.Logger,
  MVCFramework.MCP.Server,
  LibraryServiceU,
  StaffAuthU;

function TLibraryAssistantTools.CallerName: string;
begin
  if HasContext then
    Result := Context.LoggedUser.UserName
  else
    Result := 'stdio:' + GetEnvironmentVariable('USERNAME');
end;

function TLibraryAssistantTools.CallerMayDraft: Boolean;
begin
  Result := (not HasContext) or Context.LoggedUser.Roles.Contains(ROLE_LIBRARIAN);
end;

procedure TLibraryAssistantTools.Audit(const ATool, AArguments: string);
begin
  LogI(Format('tool %s by %s: %s', [ATool, CallerName, AArguments]));
end;

function TLibraryAssistantTools.OverdueLendings: TMCPToolResult;
var
  lQry: TFDQuery;
begin
  Audit('overdue_lendings', '');
  lQry := TLibraryService.OverdueLendings;
  try
    if lQry.IsEmpty then
      Result := TMCPToolResult.Text('No loan is overdue')
    else
      Result := TMCPToolResult.FromDataSet(lQry, TMCPDataSetFormat.Table);
  finally
    lQry.Free;
  end;
end;

function TLibraryAssistantTools.DraftReminder(const lending_id: Integer;
  const message: string): TMCPToolResult;
var
  lID: Integer;
begin
  Audit('draft_reminder', Format('lending_id=%d message=%s', [lending_id, message]));
  if not CallerMayDraft then
    Exit(TMCPToolResult.Error('Only a librarian can draft reminders, and ' +
      'this request runs as ' + CallerName + '. Tell the user.'));
  try
    lID := TLibraryService.DraftReminder(lending_id, message, CallerName);
    Result := TMCPToolResult.Text(Format('Draft reminder #%d saved for loan %d. ' +
      'It has NOT been sent: a librarian must approve it.', [lID, lending_id]));
  except
    on E: ELibraryRule do
      Result := TMCPToolResult.Error(E.Message);
  end;
end;

function TLibraryAssistantTools.SaveReport(const file_name,
  content: string): TMCPToolResult;
begin
  Audit('save_report', 'file_name=' + file_name);
  try
    TLibraryService.SaveReport(file_name, content);
    Result := TMCPToolResult.Text('Report saved as ' + file_name);
  except
    on E: ELibraryRule do
      Result := TMCPToolResult.Error(E.Message);
  end;
end;

initialization
  TMCPServer.Instance.RegisterToolProvider(TLibraryAssistantTools);

end.
