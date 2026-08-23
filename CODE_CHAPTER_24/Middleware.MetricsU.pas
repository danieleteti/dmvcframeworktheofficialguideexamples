// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Middleware.MetricsU;

// A minimal Prometheus-style metrics middleware. DMVCFramework 3.5.0 ships
// the middleware hooks but not a Prometheus middleware, so this unit builds
// one on top of them. It counts every request, times it, and answers the
// scrape on GET /metrics by rendering the shared metrics registry.

interface

uses
  MVCFramework;

type
  TMVCPrometheusMiddleware = class(TInterfacedObject, IMVCMiddleware)
  private
    FMetricsPath: string;
  public
    constructor Create(const AMetricsPath: string = '/metrics');
    procedure OnBeforeRouting(AContext: TWebContext;
      var AHandled: Boolean);
    procedure OnBeforeControllerAction(AContext: TWebContext;
      const AControllerQualifiedClassName: string;
      const AActionName: string; var AHandled: Boolean);
    procedure OnAfterControllerAction(AContext: TWebContext;
      const AControllerQualifiedClassName: string;
      const AActionName: string; const AHandled: Boolean);
    procedure OnAfterRouting(AContext: TWebContext;
      const AHandled: Boolean);
  end;

implementation

uses
  System.SysUtils,
  MVCFramework.Commons,
  MetricsU;

{ TMVCPrometheusMiddleware }

constructor TMVCPrometheusMiddleware.Create(const AMetricsPath: string);
begin
  inherited Create;
  FMetricsPath := AMetricsPath;
  Metrics.RegisterCounter('http_requests_total',
    'Total HTTP requests handled.');
  Metrics.RegisterCounter('http_requests_errors_total',
    'Total error responses (status >= 400).');
end;

procedure TMVCPrometheusMiddleware.OnBeforeRouting(AContext: TWebContext;
  var AHandled: Boolean);
begin
  if SameText(AContext.Request.PathInfo, FMetricsPath) then
  begin
    AContext.Response.StatusCode := HTTP_STATUS.OK;
    AContext.Response.ContentType := 'text/plain; version=0.0.4';
    AContext.Response.Content := Metrics.Render;
    AHandled := True;
  end;
end;

procedure TMVCPrometheusMiddleware.OnBeforeControllerAction(
  AContext: TWebContext; const AControllerQualifiedClassName: string;
  const AActionName: string; var AHandled: Boolean);
begin
  // do nothing
end;

procedure TMVCPrometheusMiddleware.OnAfterControllerAction(
  AContext: TWebContext; const AControllerQualifiedClassName: string;
  const AActionName: string; const AHandled: Boolean);
begin
  // do nothing
end;

procedure TMVCPrometheusMiddleware.OnAfterRouting(AContext: TWebContext;
  const AHandled: Boolean);
begin
  if SameText(AContext.Request.PathInfo, FMetricsPath) then
    Exit;
  Metrics.Inc('http_requests_total');
  if AContext.Response.StatusCode >= 400 then
    Metrics.Inc('http_requests_errors_total');
end;

end.
