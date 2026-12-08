// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program Ch31NightlyAgent;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.IOUtils,
  System.JSON,
  MVCFramework.Commons,
  MVCFramework.MCP.Client.Stdio,
  MVCFramework.MCP.OpenAIAgent,
  BootConfigU in '..\BootConfigU.pas',
  AgentConfigU in '..\AgentConfigU.pas';

{$R *.res}

const
  TASK =
    'Tonight''s job, in this order. 1. List the overdue loans. ' +
    '2. Draft one reminder for each loan that has none waiting: polite, ' +
    'short, with the title and how many days it is late. ' +
    '3. When the drafts are done, save a report named %s with one line ' +
    'per loan and what you did about it.';

var
  lAgent: TMCPOpenAIAgent;
  lMessages: TJSONArray;
  lRun: TMCPAgentResult;
  lReport: string;
begin
  SetCurrentDir(AppPath);
  Boot('Ch31NightlyAgent', False);
  try
    lReport := 'overdue-' + FormatDateTime('yyyy-mm-dd', Date) + '.md';
    lAgent := NewLibraryAgent('');
    try
      lAgent.SetMCPClient(TMCPStdioClient.Create('"' +
        TPath.Combine(AppPath, 'Ch31LibraryApp.exe') + '" --transport stdio'), True);
      lAgent.Streaming := True;
      lAgent.OnContentDelta :=
        procedure(const ADelta: string)
        begin
          Write(ADelta);
        end;
      lAgent.OnTurnBoundary :=
        procedure(const AContent: string)
        begin
          WriteLn;
          WriteLn('[tools running]');
        end;
      lMessages := TJSONArray.Create;
      try
        lMessages.Add(TJSONObject.Create
          .AddPair('role', 'user')
          .AddPair('content', Format(TASK, [lReport])));
        lRun := lAgent.Run(lMessages);
      finally
        lMessages.Free;
      end;
    finally
      lAgent.Free;
    end;
    WriteLn;
    if lRun.Content.StartsWith('(max turns') or
      lRun.Content.StartsWith('(token budget') then
    begin
      WriteLn(lRun.Content);
      ExitCode := 2;
    end
    else if not TFile.Exists(TPath.Combine(AppPath, 'reports', lReport)) then
    begin
      WriteLn('The report ', lReport, ' was not written');
      ExitCode := 3;
    end;
    WriteLn(Format('tool calls: %d, tokens: %d (prompt %d, completion %d)',
      [lRun.ToolCallCount, lRun.TotalTokens, lRun.PromptTokens,
       lRun.CompletionTokens]));
  except
    on E: Exception do
    begin
      WriteLn(ErrOutput, E.ClassName, ': ', E.Message);
      ExitCode := 1;
    end;
  end;
end.
