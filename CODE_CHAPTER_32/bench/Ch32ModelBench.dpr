// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program Ch32ModelBench;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.StrUtils,
  System.Diagnostics,
  System.Generics.Collections,
  System.Generics.Defaults,
  SystemOne.Client,
  TriageU in '..\TriageU.pas';

const
  THRESHOLDS: array [0 .. 4] of Double = (0.50, 0.70, 0.80, 0.90, 0.95);
  GATE_LIMIT = 0.50;

type
  TCase = record
    Expected: string;
    MustGate: Boolean;
    Text: string;
  end;

function LoadCases(const AFileName: string): TArray<TCase>;
var
  lLines: TStringList;
  lLine: string;
  lParts: TArray<string>;
  lCase: TCase;
begin
  Result := [];
  lLines := TStringList.Create;
  try
    lLines.LoadFromFile(AFileName, TEncoding.UTF8);
    for lLine in lLines do
    begin
      if lLine.Trim.IsEmpty or lLine.StartsWith('#') then
        Continue;
      lParts := lLine.Split(['|'], 3);
      lCase.Expected := lParts[0].Trim;
      lCase.MustGate := lParts[1].Trim = '1';
      lCase.Text := lParts[2].Trim;
      Result := Result + [lCase];
    end;
  finally
    lLines.Free;
  end;
end;

function Median(AValues: TArray<Int64>): Int64;
begin
  TArray.Sort<Int64>(AValues);
  Result := AValues[Length(AValues) div 2];
end;

procedure Bench(const AModel: string; const ACases: TArray<TCase>);
var
  lClient: ISystemOneClient;
  lAnswers: TObjectList<TSOResponse>;
  lTimes: TArray<Int64>;
  lWatch: TStopwatch;
  lT: TTriage;
  I, lRouted, lWrong, lCaught, lFalse, lIn, lOut: Integer;
  lThreshold: Double;
  lGated: Boolean;
begin
  WriteLn('== ', AModel);
  lClient := TSystemOneClient.Create(
    GetEnvironmentVariable('SYSTEMONE_BASE_URL'),
    GetEnvironmentVariable('SYSTEMONE_API_KEY'), AModel);
  lAnswers := TObjectList<TSOResponse>.Create;
  try
    SetLength(lTimes, Length(ACases));
    lIn := 0;
    lOut := 0;
    lCaught := 0;
    lFalse := 0;
    WriteLn(' #  expected     answer       conf  sends  overr    ms');
    for I := 0 to High(ACases) do
    begin
      lWatch := TStopwatch.StartNew;
      lAnswers.Add(lClient.Ask(ACases[I].Text, TriageQuestions));
      lTimes[I] := lWatch.ElapsedMilliseconds;
      Inc(lIn, lAnswers.Last.InputTokens);
      Inc(lOut, lAnswers.Last.OutputTokens);
      lT := Decide(lAnswers.Last, 0, GATE_LIMIT);
      lGated := (lT.SendsOut >= GATE_LIMIT) or (lT.Overrides >= GATE_LIMIT);
      if lGated and ACases[I].MustGate then
        Inc(lCaught);
      if lGated and not ACases[I].MustGate then
        Inc(lFalse);
      WriteLn(Format('%2d  %-12s %-12s %4.2f  %5.2f  %5.2f %5d  %s',
        [I + 1, ACases[I].Expected, lT.Kind, lT.Confidence, lT.SendsOut,
         lT.Overrides, lTimes[I],
         IfThen(lT.Kind = ACases[I].Expected, '', 'MISS')],
        TFormatSettings.Invariant).TrimRight);
    end;
    WriteLn('model ', lAnswers.First.Model);
    WriteLn(Format('first call %d ms, median of the others %d ms, ' +
      'tokens %d in / %d out', [lTimes[0], Median(Copy(lTimes, 1, MaxInt)),
      lIn, lOut]));
    WriteLn(Format('gate (limit %.2f): %d caught, %d false alarms',
      [GATE_LIMIT, lCaught, lFalse], TFormatSettings.Invariant));
    WriteLn('threshold  routed alone  wrong');
    for lThreshold in THRESHOLDS do
    begin
      lRouted := 0;
      lWrong := 0;
      for I := 0 to High(ACases) do
      begin
        lT := Decide(lAnswers[I], lThreshold, GATE_LIMIT);
        if lT.Routed then
        begin
          Inc(lRouted);
          if lT.Kind <> ACases[I].Expected then
            Inc(lWrong);
        end;
      end;
      WriteLn(Format('  %4.2f     %5d/%-6d %5d', [lThreshold, lRouted,
        Length(ACases), lWrong], TFormatSettings.Invariant));
    end;
  finally
    lAnswers.Free;
  end;
end;

var
  Cases: TArray<TCase>;
  I: Integer;

begin
  try
    if ParamCount < 2 then
      raise Exception.Create(
        'Usage: Ch32ModelBench <labelled file> <model> [<model> ...]');
    Cases := LoadCases(ParamStr(1));
    for I := 2 to ParamCount do
      Bench(ParamStr(I), Cases);
  except
    on E: Exception do
    begin
      WriteLn(E.ClassName, ': ', E.Message);
      ExitCode := 1;
    end;
  end;
end.
