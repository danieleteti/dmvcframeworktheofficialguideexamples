// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit HTTPFilters.MetricsU;

interface

uses
  MVCFramework;

function MetricsHTTPFilter(const AMetricsPath: string = '/metrics'): TMVCHTTPFilter;

implementation

uses
  System.SysUtils,
  System.Diagnostics,
  MVCFramework.Commons,
  MetricsU;

function MetricsHTTPFilter(const AMetricsPath: string): TMVCHTTPFilter;
begin
  Metrics.RegisterCounter('http_requests_total',
    'Total HTTP requests handled.');
  Metrics.RegisterCounter('http_requests_errors_total',
    'Total error responses (status >= 400).');
  Metrics.RegisterCounter('http_request_duration_ms_sum',
    'Total time spent serving requests, in milliseconds.');
  Result :=
    procedure(const AContext: TWebContext; const ANext: TMVCHTTPFilterNext)
    var
      lWatch: TStopwatch;
    begin
      if SameText(AContext.Request.PathInfo, AMetricsPath) then
      begin
        AContext.Response.StatusCode := HTTP_STATUS.OK;
        AContext.Response.ContentType := 'text/plain; version=0.0.4';
        AContext.Response.Content := Metrics.Render;
        Exit;
      end;

      lWatch := TStopwatch.StartNew;
      try
        ANext();
      finally
        Metrics.Inc('http_requests_total');
        Metrics.Inc('http_request_duration_ms_sum',
          lWatch.ElapsedMilliseconds);
        if AContext.Response.StatusCode >= 400 then
          Metrics.Inc('http_requests_errors_total');
      end;
    end;
end;

end.
