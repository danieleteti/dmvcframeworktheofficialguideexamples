// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Bundles.RequestAuditU;

interface

uses
  MVCFramework;

function RequestAuditBundle(
  const AHeaderName: string = 'X-Correlation-ID'): IMVCFilterBundle;

function RequestTimingHTTPFilter(
  const AHeaderName: string): TMVCHTTPFilter;
function ActionAuditEndpointFilter(
  const AHeaderName: string): TMVCEndpointFilter;

implementation

uses
  System.SysUtils,
  System.Diagnostics,
  MVCFramework.Logger;

function RequestTimingHTTPFilter(
  const AHeaderName: string): TMVCHTTPFilter;
begin
  Result :=
    procedure(const AContext: TWebContext;
      const ANext: TMVCHTTPFilterNext)
    var
      lID: string;
      lWatch: TStopwatch;
    begin
      lID := AContext.Request.Headers[AHeaderName];
      if lID.IsEmpty then
        lID := TGUID.NewGuid.ToString;
      AContext.Data[AHeaderName] := lID;
      lWatch := TStopwatch.StartNew;
      try
        ANext();
      finally
        AContext.Response.SetCustomHeader(AHeaderName, lID);
        AContext.Response.SetCustomHeader('X-Response-Time-ms',
          lWatch.ElapsedMilliseconds.ToString);
      end;
    end;
end;

function ActionAuditEndpointFilter(
  const AHeaderName: string): TMVCEndpointFilter;
begin
  Result :=
    function(const AContext: TWebContext;
      const ANext: TMVCEndpointFilterNext): IMVCResponse
    var
      lStatus: Integer;
    begin
      Result := ANext();
      if Result = nil then
        lStatus := AContext.Response.StatusCode
      else
        lStatus := Result.StatusCode;
      LogI(Format('[%s] %s %s -> %s (%d)', [
        AContext.Data[AHeaderName],
        AContext.Request.HTTPMethodAsString,
        AContext.Request.PathInfo,
        AContext.ActionQualifiedName,
        lStatus]), 'audit');
    end;
end;

function RequestAuditBundle(
  const AHeaderName: string): IMVCFilterBundle;
begin
  Result := TMVCFilterBundle.Create(
    [RequestTimingHTTPFilter(AHeaderName)],
    [ActionAuditEndpointFilter(AHeaderName)]);
end;

end.
