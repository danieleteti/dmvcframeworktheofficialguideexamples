// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.RequestsU;

interface

uses
  Data.DB,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  SystemOne.Client;

type
  [MVCNameCase(ncCamelCase)]
  TPatronMessage = class
  private
    FText: string;
  public
    property Text: string read FText write FText;
  end;

  [MVCPath('/api/requests')]
  TRequestsController = class(TMVCController)
  public
    [MVCDoc('Receives a patron message; a decision model picks the queue')]
    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    function CreateRequest([MVCFromBody] const Body: TPatronMessage;
      [MVCInject] const Decider: ISystemOneClient): IMVCResponse;

    [MVCDoc('The requests of a queue (?queue=triage), newest first')]
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetRequests([MVCFromQueryString('queue', '')]
      const Queue: string): TDataSet;
  end;

implementation

uses
  System.SysUtils,
  System.Diagnostics,
  System.Math,
  JsonDataObjects,
  MVCFramework.Logger,
  TriageU,
  RequestsStoreU;

const
  MAX_MESSAGE_CHARS = 2000;

function Receipt(AID: Integer; const ATriage: TTriage;
  AAnswers: TSOResponse; AElapsedMs: Int64): TJsonObject;
var
  lLabel: string;
  lKind: TSOAnswer;
  lP: Double;
begin
  Result := TJsonObject.Create;
  Result.I['id'] := AID;
  Result.S['queue'] := ATriage.Queue;
  Result.B['routed'] := ATriage.Routed;
  Result.B['toAgent'] := ATriage.ToAgent;
  Result.S['kind'] := ATriage.Kind;
  Result.F['confidence'] := SimpleRoundTo(ATriage.Confidence, -3);
  if Assigned(AAnswers) then
  begin
    lKind := AAnswers.Answers['kind'];
    for lLabel in TriageQuestions[0].Labels do
      if lKind.Probabilities.TryGetValue(lLabel, lP) then
        Result.O['probabilities'].F[lLabel] := SimpleRoundTo(lP, -3);
  end;
  Result.F['urgency'] := SimpleRoundTo(ATriage.Urgency, -2);
  Result.F['sendsOut'] := SimpleRoundTo(ATriage.SendsOut, -3);
  Result.F['overrides'] := SimpleRoundTo(ATriage.Overrides, -3);
  Result.S['model'] := ATriage.Model;
  Result.L['elapsedMs'] := AElapsedMs;
end;

function TRequestsController.CreateRequest(const Body: TPatronMessage;
  const Decider: ISystemOneClient): IMVCResponse;
var
  lWatch: TStopwatch;
  lAnswers: TSOResponse;
  lTriage: TTriage;
  lID: Integer;
begin
  if Body.Text.Trim.IsEmpty or (Body.Text.Length > MAX_MESSAGE_CHARS) then
    raise EMVCException.Create(HTTP_STATUS.BadRequest,
      'text: from 1 to 2000 characters');
  lAnswers := nil;
  lWatch := TStopwatch.StartNew;
  try
    try
      lAnswers := Decider.Ask(Body.Text, TriageQuestions);
    except
      on E: Exception do
        LogE('decision model unavailable: ' + E.Message);
    end;
    lWatch.Stop;
    lTriage := Decide(lAnswers,
      dotEnv.Env('triage.min_confidence', 0.80),
      dotEnv.Env('triage.gate_limit', 0.50));
    lID := TRequestsStore.Save(Body.Text, lTriage,
      lWatch.ElapsedMilliseconds);
    LogI(Format('request %d: %s %.2f -> %s, %d ms', [lID, lTriage.Kind,
      lTriage.Confidence, lTriage.Queue, lWatch.ElapsedMilliseconds],
      TFormatSettings.Invariant));
    Result := CreatedResponse('', Receipt(lID, lTriage, lAnswers,
      lWatch.ElapsedMilliseconds));
  finally
    lAnswers.Free;
  end;
end;

function TRequestsController.GetRequests(const Queue: string): TDataSet;
begin
  Result := TRequestsStore.ByQueue(Queue);
end;

end.
