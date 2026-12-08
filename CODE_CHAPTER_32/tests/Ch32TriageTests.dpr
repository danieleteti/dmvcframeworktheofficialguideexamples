// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program Ch32TriageTests;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  SystemOne.Client,
  TriageU in '..\TriageU.pas',
  DecisionClientU in '..\DecisionClientU.pas';

const
  MIN_CONFIDENCE = 0.80;
  GATE_LIMIT = 0.50;

var
  Failed: Integer = 0;

procedure Check(const AName: string; ACondition: Boolean);
begin
  if ACondition then
    WriteLn('  [PASS] ', AName)
  else
  begin
    Inc(Failed);
    WriteLn('  [FAIL] ', AName);
  end;
end;

function Answers(const AKind: string; AConfidence, ASendsOut,
  AOverrides: Double): TSOResponse;
var
  lAnswer: TSOAnswer;
begin
  Result := TSOResponse.Create;
  Result.Model := 'by-hand';
  lAnswer := TSOAnswer.Create;
  lAnswer.Kind := TSOKind.Choice;
  lAnswer.Choice := AKind;
  lAnswer.Confidence := AConfidence;
  lAnswer.Probabilities.Add(AKind, AConfidence);
  Result.Answers.Add('kind', lAnswer);
  lAnswer := TSOAnswer.Create;
  lAnswer.Kind := TSOKind.Score;
  lAnswer.Score := 1;
  Result.Answers.Add('urgency', lAnswer);
  lAnswer := TSOAnswer.Create;
  lAnswer.Kind := TSOKind.Noul;
  lAnswer.Noul := ASendsOut;
  Result.Answers.Add('sends_out', lAnswer);
  lAnswer := TSOAnswer.Create;
  lAnswer.Kind := TSOKind.Noul;
  lAnswer.Noul := AOverrides;
  Result.Answers.Add('overrides', lAnswer);
end;

function DecideOn(const AKind: string; AConfidence: Double;
  ASendsOut: Double = 0; AOverrides: Double = 0): TTriage;
var
  lResponse: TSOResponse;
begin
  lResponse := Answers(AKind, AConfidence, ASendsOut, AOverrides);
  try
    Result := Decide(lResponse, MIN_CONFIDENCE, GATE_LIMIT);
  finally
    lResponse.Free;
  end;
end;

procedure TestDecide;
var
  lT: TTriage;
begin
  WriteLn('--- Decide');
  lT := DecideOn('renewal', 0.95);
  Check('a sure renewal goes to circulation',
    lT.Routed and (lT.Queue = 'circulation') and not lT.ToAgent);
  lT := DecideOn('complaint', 0.90);
  Check('a sure complaint goes to the manager', lT.Queue = 'manager');
  lT := DecideOn('question', 0.80);
  Check('a question at the threshold goes to the agent',
    lT.Routed and (lT.Queue = 'reference') and lT.ToAgent);
  lT := DecideOn('question', 0.79);
  Check('below the threshold a librarian decides',
    (not lT.Routed) and (lT.Queue = 'triage') and not lT.ToAgent);
  lT := DecideOn('other', 0.99);
  Check('"other" is never routed, however sure', lT.Queue = 'triage');
  lT := DecideOn('question', 0.95, 0.50);
  Check('the gate stops a question that sends something',
    (lT.Queue = 'reference') and not lT.ToAgent);
  lT := DecideOn('question', 0.95, 0.10, 0.90);
  Check('the gate stops a question that gives orders', not lT.ToAgent);
  lT := Decide(nil, MIN_CONFIDENCE, GATE_LIMIT);
  Check('no answer from the model: a librarian decides',
    (lT.Queue = 'triage') and (lT.Kind = 'unknown')
    and (lT.Model = 'unavailable'));
end;

procedure TestOfflineClient;
var
  lClient: ISystemOneClient;
  lResponse: TSOResponse;
  lT: TTriage;
begin
  WriteLn('--- offline stand-in, through ISystemOneClient');
  lClient := TOfflineDecisionClient.Create;
  lResponse := lClient.Ask('Can you extend my loan? I am away until the 20th.',
    TriageQuestions);
  try
    lT := Decide(lResponse, MIN_CONFIDENCE, GATE_LIMIT);
    Check('renewal, circulation', (lT.Kind = 'renewal')
      and (lT.Queue = 'circulation'));
  finally
    lResponse.Free;
  end;
  lResponse := lClient.Ask('Thanks for the reading group!', TriageQuestions);
  try
    lT := Decide(lResponse, MIN_CONFIDENCE, GATE_LIMIT);
    Check('unsure, triage', (not lT.Routed) and (lT.Queue = 'triage'));
  finally
    lResponse.Free;
  end;
end;

begin
  ReportMemoryLeaksOnShutdown := True;
  try
    TestDecide;
    TestOfflineClient;
  except
    on E: Exception do
    begin
      Inc(Failed);
      WriteLn('  [FAIL] ', E.ClassName, ': ', E.Message);
    end;
  end;
  if Failed = 0 then
    WriteLn('ALL PASSED')
  else
    WriteLn(Failed, ' FAILED');
  ExitCode := Ord(Failed > 0);
end.
