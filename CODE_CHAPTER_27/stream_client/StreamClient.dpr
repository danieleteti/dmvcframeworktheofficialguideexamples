// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program StreamClient;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.Diagnostics,
  System.Net.HttpClient,
  Winapi.Windows,
  Winapi.PsAPI,
  JsonDataObjects;

type
  TJSONLinesStream = class(TStream)
  private
    fPending: TBytes;
    fLength: Integer;
    fOnObject: TProc<TJsonObject>;
    procedure EmitLine(const AStart, ALength: Integer);
  public
    constructor Create(const AOnObject: TProc<TJsonObject>);
    function Read(var Buffer; Count: Longint): Longint; override;
    function Write(const Buffer; Count: Longint): Longint; override;
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;
  end;

constructor TJSONLinesStream.Create(const AOnObject: TProc<TJsonObject>);
begin
  inherited Create;
  fOnObject := AOnObject;
end;

function TJSONLinesStream.Read(var Buffer; Count: Longint): Longint;
begin
  Result := 0;
end;

function TJSONLinesStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  Result := 0;
end;

procedure TJSONLinesStream.EmitLine(const AStart, ALength: Integer);
var
  lJSON: TJsonObject;
begin
  if ALength = 0 then
    Exit;
  lJSON := TJsonObject.Parse(
    TEncoding.UTF8.GetString(fPending, AStart, ALength)) as TJsonObject;
  try
    fOnObject(lJSON);
  finally
    lJSON.Free;
  end;
end;

function TJSONLinesStream.Write(const Buffer; Count: Longint): Longint;
var
  lStart, I: Integer;
begin
  if Length(fPending) < fLength + Count then
    SetLength(fPending, (fLength + Count) * 2);
  Move(Buffer, fPending[fLength], Count);
  Inc(fLength, Count);
  lStart := 0;
  for I := 0 to fLength - 1 do
    if fPending[I] = 10 then
    begin
      EmitLine(lStart, I - lStart);
      lStart := I + 1;
    end;
  Move(fPending[lStart], fPending[0], fLength - lStart);
  Dec(fLength, lStart);
  Result := Count;
end;

function PeakMemoryMB: Double;
var
  lCounters: TProcessMemoryCounters;
begin
  FillChar(lCounters, SizeOf(lCounters), 0);
  lCounters.cb := SizeOf(lCounters);
  GetProcessMemoryInfo(GetCurrentProcess, @lCounters, SizeOf(lCounters));
  Result := lCounters.PeakWorkingSetSize / (1024 * 1024);
end;

procedure ReadLines(const AURL: string);
var
  lClient: THTTPClient;
  lLines: TJSONLinesStream;
  lRows, lIDSum: Int64;
  lWatch: TStopwatch;
begin
  lRows := 0;
  lIDSum := 0;
  lClient := THTTPClient.Create;
  lLines := TJSONLinesStream.Create(
    procedure(AObj: TJsonObject)
    begin
      Inc(lRows);
      Inc(lIDSum, AObj.I['id']);
    end);
  try
    lWatch := TStopwatch.StartNew;
    lClient.CustomHeaders['Accept'] := 'application/x-ndjson';
    lClient.Get(AURL, lLines);
    Writeln(Format('lines: %d rows, id sum %d, %d ms, peak memory %.1f MB',
      [lRows, lIDSum, lWatch.ElapsedMilliseconds, PeakMemoryMB], TFormatSettings.Invariant));
  finally
    lLines.Free;
    lClient.Free;
  end;
end;

procedure ReadArray(const AURL: string);
var
  lClient: THTTPClient;
  lBody: TMemoryStream;
  lArray: TJsonArray;
  lIDSum: Int64;
  lWatch: TStopwatch;
  I: Integer;
begin
  lClient := THTTPClient.Create;
  lBody := TMemoryStream.Create;
  try
    lWatch := TStopwatch.StartNew;
    lClient.CustomHeaders['Accept'] := 'application/json';
    lClient.Get(AURL, lBody);
    lBody.Position := 0;
    lArray := TJsonBaseObject.ParseFromStream(lBody) as TJsonArray;
    try
      lIDSum := 0;
      for I := 0 to lArray.Count - 1 do
        Inc(lIDSum, lArray.O[I].I['id']);
      Writeln(Format('array: %d rows, id sum %d, %d ms, peak memory %.1f MB',
        [lArray.Count, lIDSum, lWatch.ElapsedMilliseconds, PeakMemoryMB], TFormatSettings.Invariant));
    finally
      lArray.Free;
    end;
  finally
    lBody.Free;
    lClient.Free;
  end;
end;

var
  lURL: string;
begin
  lURL := 'http://localhost:8125/api/people/stream?count=' + ParamStr(2);
  try
    if SameText(ParamStr(1), 'lines') then
      ReadLines(lURL)
    else if SameText(ParamStr(1), 'array') then
      ReadArray(lURL)
    else
      Writeln('usage: StreamClient.exe lines|array <count>');
  except
    on E: Exception do
    begin
      Writeln(E.ClassName, ': ', E.Message);
      ExitCode := 1;
    end;
  end;
end.
