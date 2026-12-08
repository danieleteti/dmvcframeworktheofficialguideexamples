// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.AssistantU;

interface

uses
  Data.DB,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons;

type
  [MVCNameCase(ncCamelCase)]
  TAssistantRequest = class
  private
    FQuestion: string;
  public
    property Question: string read FQuestion write FQuestion;
  end;

  [MVCNameCase(ncCamelCase)]
  TAssistantAnswer = class
  private
    FAnswer: string;
    FToolCalls: Integer;
    FPromptTokens: Integer;
    FCompletionTokens: Integer;
  public
    property Answer: string read FAnswer write FAnswer;
    property ToolCalls: Integer read FToolCalls write FToolCalls;
    property PromptTokens: Integer read FPromptTokens write FPromptTokens;
    property CompletionTokens: Integer read FCompletionTokens write FCompletionTokens;
  end;

  [MVCPath('/api')]
  TAssistantController = class(TMVCController)
  public
    [MVCDoc('Runs the library assistant for the caller, with the caller''s rights')]
    [MVCPath('/assistant')]
    [MVCHTTPMethod([httpPOST])]
    function Ask([MVCFromBody] const Request: TAssistantRequest): TAssistantAnswer;

    [MVCDoc('Reminders drafted by people or agents, waiting for approval')]
    [MVCPath('/reminders')]
    [MVCHTTPMethod([httpGET])]
    function GetPendingReminders: TDataSet;

    [MVCDoc('Approves a draft reminder: librarians only')]
    [MVCPath('/reminders/($ID)/approve')]
    [MVCHTTPMethod([httpPOST])]
    function ApproveReminder(const ID: Integer): IMVCResponse;
  end;

implementation

uses
  System.SysUtils,
  System.JSON,
  MVCFramework.Logger,
  MVCFramework.MCP.OpenAIAgent,
  AgentConfigU,
  LibraryServiceU,
  StaffAuthU;

const
  MAX_QUESTION_CHARS = 2000;

function TAssistantController.Ask(
  const Request: TAssistantRequest): TAssistantAnswer;
var
  lAgent: TMCPOpenAIAgent;
  lMessages: TJSONArray;
  lRun: TMCPAgentResult;
begin
  if Request.Question.Trim.IsEmpty or
    (Request.Question.Length > MAX_QUESTION_CHARS) then
    raise EMVCException.Create(HTTP_STATUS.BadRequest,
      'question: from 1 to 2000 characters');
  lAgent := NewLibraryAgent(dotEnv.Env('assistant.mcp_url',
    'http://localhost:9321/mcp'));
  try
    lAgent.MCPBearerToken := Context.Request.Headers['Authorization']
      .Substring(Length('Bearer ')).Trim;
    lMessages := TJSONArray.Create;
    try
      lMessages.Add(TJSONObject.Create
        .AddPair('role', 'user')
        .AddPair('content', Request.Question));
      lRun := lAgent.Run(lMessages);
    finally
      lMessages.Free;
    end;
  finally
    lAgent.Free;
  end;
  LogI(Format('assistant: %s, %d tool calls, %d tokens',
    [Context.LoggedUser.UserName, lRun.ToolCallCount, lRun.TotalTokens]));
  Result := TAssistantAnswer.Create;
  Result.Answer := lRun.Content;
  Result.ToolCalls := lRun.ToolCallCount;
  Result.PromptTokens := lRun.PromptTokens;
  Result.CompletionTokens := lRun.CompletionTokens;
end;

function TAssistantController.GetPendingReminders: TDataSet;
begin
  Result := TLibraryService.PendingReminders;
end;

function TAssistantController.ApproveReminder(const ID: Integer): IMVCResponse;
begin
  if not Context.LoggedUser.Roles.Contains(ROLE_LIBRARIAN) then
    Exit(ForbiddenResponse('Only a librarian can approve a reminder'));
  TLibraryService.ApproveReminder(ID, Context.LoggedUser.UserName);
  Result := OKResponse(Format('Reminder %d approved by %s',
    [ID, Context.LoggedUser.UserName]));
end;

end.
