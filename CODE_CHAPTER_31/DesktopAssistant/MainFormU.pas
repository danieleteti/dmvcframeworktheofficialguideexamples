// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit MainFormU;

interface

uses
  System.Classes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  MVCFramework,
  MVCFramework.Server.Intf;

type
  TMainForm = class(TForm)
  private
    FQuestion: TEdit;
    FAsk: TButton;
    FAnswer: TMemo;
    FEngine: TMVCEngine;
    FServer: IMVCServer;
    FToken: string;
    FBusy: Boolean;
    procedure StartMCPServer;
    procedure AskClick(Sender: TObject);
    procedure AppendAnswer(const AText: string);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

implementation

uses
  System.SysUtils,
  System.JSON,
  System.NetEncoding,
  MVCFramework.Commons,
  MVCFramework.Filters,
  MVCFramework.Crypt.Utils,
  MVCFramework.Server.Factory,
  MVCFramework.MCP.Types,
  MVCFramework.MCP.Server,
  MVCFramework.MCP.Session,
  MVCFramework.MCP.OpenAIAgent,
  AgentConfigU,
  StaffAuthU;

const
  MCP_PORT = 9322;

constructor TMainForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := 'Municipal Library - Assistant';
  Width := 760;
  Height := 520;
  Position := poScreenCenter;
  OnCloseQuery := FormCloseQuery;

  FAnswer := TMemo.Create(Self);
  FAnswer.Parent := Self;
  FAnswer.Align := alClient;
  FAnswer.ReadOnly := True;
  FAnswer.ScrollBars := ssVertical;

  FAsk := TButton.Create(Self);
  FAsk.Parent := Self;
  FAsk.Align := alBottom;
  FAsk.Caption := 'Ask';
  FAsk.OnClick := AskClick;

  FQuestion := TEdit.Create(Self);
  FQuestion.Parent := Self;
  FQuestion.Align := alBottom;
  FQuestion.Text := 'Which loans are overdue?';

  StartMCPServer;
end;

destructor TMainForm.Destroy;
begin
  if Assigned(FServer) then
    FServer.Stop;
  FServer := nil;
  FEngine.Free;
  inherited;
end;

procedure TMainForm.StartMCPServer;
begin
  FToken := TNetEncoding.Base64URL.EncodeBytesToString(RandomBytes(32));
  FEngine := TMVCEngine.Create(
    procedure(AConfig: TMVCConfig)
    begin
      AConfig[TMVCConfigKey.DefaultContentType] := TMVCMediaType.APPLICATION_JSON;
    end);
  FEngine.Use(BearerAuthHTTPFilter(StaffTokens([TStaffToken.Create(
    GetEnvironmentVariable('USERNAME'), FToken, ROLE_LIBRARIAN)]), MCP_ENDPOINT));
  FEngine.Use(AllowedHostHTTPFilter([], MCP_ENDPOINT));
  FEngine.AddController(TMCPSessionController);
  FEngine.PublishObject(
    function: TObject
    begin
      Result := TMCPServer.Instance.CreatePublishedEndpoint;
    end, MCP_ENDPOINT);
  FServer := TMVCServerFactory.CreateIndyDirect(FEngine);
  FServer.Listen(MCP_PORT, 'localhost');
end;

procedure TMainForm.AppendAnswer(const AText: string);
begin
  FAnswer.SelStart := FAnswer.GetTextLen;
  FAnswer.SelText := AText;
end;

procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := not FBusy;
end;

procedure TMainForm.AskClick(Sender: TObject);
var
  lQuestion: string;
begin
  lQuestion := Trim(FQuestion.Text);
  if lQuestion.IsEmpty then
    Exit;
  FBusy := True;
  FAsk.Enabled := False;
  AppendAnswer(sLineBreak + '> ' + lQuestion + sLineBreak);
  TThread.CreateAnonymousThread(
    procedure
    var
      lAgent: TMCPOpenAIAgent;
      lMessages: TJSONArray;
      lRun: TMCPAgentResult;
      lSummary: string;
    begin
      try
        lAgent := NewLibraryAgent(Format('http://localhost:%d/mcp', [MCP_PORT]));
        try
          lAgent.MCPBearerToken := FToken;
          lAgent.Streaming := True;
          lAgent.OnContentDelta :=
            procedure(const ADelta: string)
            begin
              TThread.Queue(nil,
                procedure
                begin
                  AppendAnswer(ADelta);
                end);
            end;
          lAgent.OnTurnBoundary :=
            procedure(const AContent: string)
            begin
              TThread.Queue(nil,
                procedure
                begin
                  AppendAnswer(sLineBreak + '[tools running]' + sLineBreak);
                end);
            end;
          lMessages := TJSONArray.Create;
          try
            lMessages.Add(TJSONObject.Create
              .AddPair('role', 'user')
              .AddPair('content', lQuestion));
            lRun := lAgent.Run(lMessages);
          finally
            lMessages.Free;
          end;
          lSummary := Format('%s[%d tool calls, %d tokens]%s',
            [sLineBreak, lRun.ToolCallCount, lRun.TotalTokens, sLineBreak]);
        finally
          lAgent.Free;
        end;
      except
        on E: Exception do
          lSummary := sLineBreak + 'Error: ' + E.Message + sLineBreak;
      end;
      TThread.Queue(nil,
        procedure
        begin
          AppendAnswer(lSummary);
          FAsk.Enabled := True;
          FBusy := False;
        end);
    end).Start;
end;

end.
