// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit MetricsU;

// A thread-safe source of fake server metrics. The WebSocket
// server reads a fresh sample for every connected client on its
// periodic tick, possibly from several threads at once, so the
// state behind Sample is guarded by a critical section.

interface

uses
  System.SysUtils,
  System.Math,
  System.SyncObjs;

type
  TMetrics = class
  private
    FLock: TCriticalSection;
    FRequests: Int64;
    FCpu: Integer;
    FMemory: Integer;
  public
    constructor Create;
    destructor Destroy; override;

    // Advance the counters a little and return a JSON snapshot.
    function Sample: string;
  end;

implementation

constructor TMetrics.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FRequests := 0;
  FCpu := 20;
  FMemory := 40;
end;

destructor TMetrics.Destroy;
begin
  FLock.Free;
  inherited;
end;

function TMetrics.Sample: string;
var
  LCpu, LMemory: Integer;
  LRequests: Int64;
begin
  FLock.Enter;
  try
    Inc(FRequests, Random(25) + 1);
    // Random walk kept inside a sensible range.
    FCpu := Max(2, Min(99, FCpu + Random(21) - 10));
    FMemory := Max(10, Min(95, FMemory + Random(11) - 5));
    LCpu := FCpu;
    LMemory := FMemory;
    LRequests := FRequests;
  finally
    FLock.Leave;
  end;

  Result := Format(
    '{"cpu":%d,"memory":%d,"requests":%d,"time":"%s"}',
    [LCpu, LMemory, LRequests, FormatDateTime('hh:nn:ss', Now)]);
end;

end.
