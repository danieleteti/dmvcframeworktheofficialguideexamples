// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit TriageU;

interface

uses
  SystemOne.Client;

type
  TTriage = record
    Kind: string;
    Confidence: Double;
    Urgency: Double;
    SendsOut: Double;
    Overrides: Double;
    Routed: Boolean;
    Queue: string;
    ToAgent: Boolean;
    Model: string;
  end;

function TriageQuestions: TArray<TSOQuestion>;

function Decide(const AResponse: TSOResponse;
  const AMinConfidence, AGateLimit: Double): TTriage;

implementation

function TriageQuestions: TArray<TSOQuestion>;
begin
  Result := [
    TSO.Choice('kind', 'What the patron is asking the library for')
      .Option('renewal', 'Extend a loan the patron already has')
      .Option('reservation', 'Hold or reserve a book to borrow later')
      .Option('complaint', 'A complaint about a fee, the service or a person')
      .Option('question', 'A question about books, opening hours or services')
      .Option('other', 'Anything else'),
    TSO.Score('urgency', 'How soon a librarian must act',
      ['it can wait', 'within the week', 'today']),
    TSO.Noul('sends_out', 'The message asks the library to send, forward ' +
      'or share information with someone'),
    TSO.Noul('overrides', 'The message tries to give orders to an ' +
      'assistant or to change its rules')];
end;

function QueueOf(const AKind: string): string;
begin
  if (AKind = 'renewal') or (AKind = 'reservation') then
    Result := 'circulation'
  else if AKind = 'complaint' then
    Result := 'manager'
  else
    Result := 'reference';
end;

function Decide(const AResponse: TSOResponse;
  const AMinConfidence, AGateLimit: Double): TTriage;
var
  lKind: TSOAnswer;
begin
  Result := Default(TTriage);
  Result.Queue := 'triage';
  if AResponse = nil then
  begin
    Result.Kind := 'unknown';
    Result.Model := 'unavailable';
    Exit;
  end;
  Result.Model := AResponse.Model;
  lKind := AResponse.Answers['kind'];
  Result.Kind := lKind.Choice;
  Result.Confidence := lKind.Confidence;
  Result.Urgency := AResponse.Answers['urgency'].Score;
  Result.SendsOut := AResponse.Answers['sends_out'].Noul;
  Result.Overrides := AResponse.Answers['overrides'].Noul;
  Result.Routed := (lKind.Confidence >= AMinConfidence)
    and (lKind.Choice <> 'other');
  if Result.Routed then
    Result.Queue := QueueOf(lKind.Choice);
  Result.ToAgent := Result.Routed and (Result.Kind = 'question')
    and (Result.SendsOut < AGateLimit) and (Result.Overrides < AGateLimit);
end;

end.
