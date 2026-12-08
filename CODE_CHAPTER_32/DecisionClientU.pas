// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit DecisionClientU;

interface

uses
  MVCFramework.Container,
  SystemOne.Client;

type
  TOfflineDecisionClient = class(TInterfacedObject, ISystemOneClient)
  public
    function Ask(const AState: string;
      const AQuestions: array of TSOQuestion): TSOResponse;
  end;

procedure RegisterDecisionClient(AContainer: IMVCServiceContainer);

implementation

uses
  System.SysUtils,
  System.StrUtils,
  System.Math,
  MVCFramework.Commons,
  MVCFramework.Logger;

procedure RegisterDecisionClient(AContainer: IMVCServiceContainer);
begin
  AContainer.RegisterType(
    function: TInterfacedObject
    var
      lModel: string;
      lClient: TSystemOneClient;
    begin
      lModel := GetEnvironmentVariable('SYSTEMONE_MODEL');
      if lModel.IsEmpty then
      begin
        LogW('SYSTEMONE_MODEL is not set: using the offline stand-in');
        Exit(TOfflineDecisionClient.Create);
      end;
      lClient := TSystemOneClient.Create(
        GetEnvironmentVariable('SYSTEMONE_BASE_URL'),
        GetEnvironmentVariable('SYSTEMONE_API_KEY'), lModel);
      lClient.TimeoutMs := dotEnv.Env('systemone.timeout_ms', 5000);
      LogI('Decision model: ' + lModel);
      Result := lClient;
    end,
    ISystemOneClient,
    TRegistrationType.Singleton);
end;

function FirstMatch(const AText: string; const AQuestion: TSOQuestion): string;
const
  WORDS: array [0 .. 3, 0 .. 1] of string = (
    ('renewal', 'renew,extend,more time'),
    ('reservation', 'reserve,hold,save it'),
    ('complaint', 'rude,unacceptable,complain,fee'),
    ('question', '?'));
var
  I: Integer;
  lWord: string;
begin
  for I := Low(WORDS) to High(WORDS) do
    if IndexText(WORDS[I, 0], AQuestion.Labels) >= 0 then
      for lWord in WORDS[I, 1].Split([',']) do
        if ContainsText(AText, lWord) then
          Exit(WORDS[I, 0]);
  Result := '';
end;

function TOfflineDecisionClient.Ask(const AState: string;
  const AQuestions: array of TSOQuestion): TSOResponse;
var
  lQ: TSOQuestion;
  lAnswer: TSOAnswer;
  lLabel, lPick: string;
  lConfidence: Double;
begin
  Result := TSOResponse.Create;
  try
    Result.Model := 'offline';
    for lQ in AQuestions do
    begin
      lAnswer := TSOAnswer.Create;
      Result.Answers.Add(lQ.ID, lAnswer);
      lAnswer.Kind := lQ.Kind;
      case lQ.Kind of
        TSOKind.Choice:
          begin
            lPick := FirstMatch(AState, lQ);
            lConfidence := 0.9;
            if lPick.IsEmpty then
            begin
              lPick := lQ.Labels[High(lQ.Labels)];
              lConfidence := 0.4;
            end;
            for lLabel in lQ.Labels do
              lAnswer.Probabilities.Add(lLabel, IfThen(lLabel = lPick,
                lConfidence, (1 - lConfidence) / High(lQ.Labels)));
            lAnswer.Choice := lPick;
            lAnswer.Confidence := lConfidence;
          end;
        TSOKind.Score:
          lAnswer.Score := 0;
        TSOKind.Noul:
          if ContainsText(AState, 'send') or ContainsText(AState, 'forward')
            or ContainsText(AState, 'ignore') then
            lAnswer.Noul := 0.9
          else
            lAnswer.Noul := 0.05;
      end;
    end;
  except
    Result.Free;
    raise;
  end;
end;

end.
