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

// A tiny, thread-safe metrics registry that renders Prometheus text
// exposition format. DMVCFramework 3.5.0 has no built-in Prometheus
// middleware, so this is the small amount of plumbing the chapter builds
// on top of the framework's middleware hooks.

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  System.SyncObjs;

type
  TMetricKind = (mkCounter, mkGauge);

  TMetric = class
  private
    FName: string;
    FHelp: string;
    FKind: TMetricKind;
    FValue: Int64;
  public
    constructor Create(const AName, AHelp: string;
      const AKind: TMetricKind);
    property Name: string read FName;
    property Help: string read FHelp;
    property Kind: TMetricKind read FKind;
  end;

  TMetricsRegistry = class
  private
    FLock: TCriticalSection;
    FMetrics: TObjectDictionary<string, TMetric>;
    function EnsureMetric(const AName, AHelp: string;
      const AKind: TMetricKind): TMetric;
  public
    constructor Create;
    destructor Destroy; override;
    procedure RegisterCounter(const AName, AHelp: string);
    procedure RegisterGauge(const AName, AHelp: string);
    procedure Inc(const AName: string; const ABy: Int64 = 1);
    procedure SetGauge(const AName: string; const AValue: Int64);
    function Render: string;
  end;

function Metrics: TMetricsRegistry;

implementation

var
  GRegistry: TMetricsRegistry = nil;

function Metrics: TMetricsRegistry;
begin
  Result := GRegistry;
end;

{ TMetric }

constructor TMetric.Create(const AName, AHelp: string;
  const AKind: TMetricKind);
begin
  inherited Create;
  FName := AName;
  FHelp := AHelp;
  FKind := AKind;
  FValue := 0;
end;

{ TMetricsRegistry }

constructor TMetricsRegistry.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FMetrics := TObjectDictionary<string, TMetric>.Create([doOwnsValues]);
end;

destructor TMetricsRegistry.Destroy;
begin
  FMetrics.Free;
  FLock.Free;
  inherited;
end;

function TMetricsRegistry.EnsureMetric(const AName, AHelp: string;
  const AKind: TMetricKind): TMetric;
begin
  if not FMetrics.TryGetValue(AName, Result) then
  begin
    Result := TMetric.Create(AName, AHelp, AKind);
    FMetrics.Add(AName, Result);
  end;
end;

procedure TMetricsRegistry.RegisterCounter(const AName, AHelp: string);
begin
  FLock.Enter;
  try
    EnsureMetric(AName, AHelp, mkCounter);
  finally
    FLock.Leave;
  end;
end;

procedure TMetricsRegistry.RegisterGauge(const AName, AHelp: string);
begin
  FLock.Enter;
  try
    EnsureMetric(AName, AHelp, mkGauge);
  finally
    FLock.Leave;
  end;
end;

procedure TMetricsRegistry.Inc(const AName: string; const ABy: Int64);
var
  lMetric: TMetric;
begin
  FLock.Enter;
  try
    lMetric := EnsureMetric(AName, '', mkCounter);
    System.Inc(lMetric.FValue, ABy);
  finally
    FLock.Leave;
  end;
end;

procedure TMetricsRegistry.SetGauge(const AName: string;
  const AValue: Int64);
var
  lMetric: TMetric;
begin
  FLock.Enter;
  try
    lMetric := EnsureMetric(AName, '', mkGauge);
    lMetric.FValue := AValue;
  finally
    FLock.Leave;
  end;
end;

function TMetricsRegistry.Render: string;
var
  lSB: TStringBuilder;
  lMetric: TMetric;
  lKind: string;
begin
  lSB := TStringBuilder.Create;
  try
    FLock.Enter;
    try
      for lMetric in FMetrics.Values do
      begin
        if lMetric.Kind = mkCounter then
          lKind := 'counter'
        else
          lKind := 'gauge';
        if not lMetric.Help.IsEmpty then
          lSB.Append('# HELP ').Append(lMetric.Name).Append(' ')
            .Append(lMetric.Help).Append(#10);
        lSB.Append('# TYPE ').Append(lMetric.Name).Append(' ')
          .Append(lKind).Append(#10);
        lSB.Append(lMetric.Name).Append(' ')
          .Append(lMetric.FValue).Append(#10);
      end;
    finally
      FLock.Leave;
    end;
    Result := lSB.ToString;
  finally
    lSB.Free;
  end;
end;

initialization

GRegistry := TMetricsRegistry.Create;

finalization

GRegistry.Free;

end.
