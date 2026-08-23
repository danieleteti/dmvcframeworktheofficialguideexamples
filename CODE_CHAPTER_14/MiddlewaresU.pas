// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit MiddlewaresU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.LRUCache,
  System.Generics.Collections,
  System.SysUtils;

type
  // A small custom middleware. It assigns a correlation id to
  // every request (or honors the one the client sent), and
  // measures how long the request takes, returning both as
  // response headers. This shows the OnBeforeRouting and
  // OnAfterControllerAction hooks working together.
  TRequestTimingMiddleware = class(TInterfacedObject, IMVCMiddleware)
  protected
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

  // A minimal LRU response cache for GET requests, built on
  // top of TMVCLRUCache. It short-circuits the pipeline on a
  // cache hit (sets AHandled := True in OnBeforeRouting) and
  // stores the rendered body in OnAfterControllerAction.
  TLRUResponseCacheMiddleware = class(TInterfacedObject,
    IMVCMiddleware)
  private type
    TCachedResponse = class
    public
      Body: string;
      ContentType: string;
    end;
  private
    fCache: TMVCLRUCache<TCachedResponse>;
    function CacheKeyFor(AContext: TWebContext): string;
  protected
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
  public
    constructor Create(const ACapacity: Integer = 128);
    destructor Destroy; override;
  end;

implementation

uses
  System.Diagnostics,
  System.Classes,
  MVCFramework.Logger;

const
  CORRELATION_HEADER = 'X-Correlation-ID';
  STOPWATCH_KEY = '__request_stopwatch';

{ TRequestTimingMiddleware }

procedure TRequestTimingMiddleware.OnBeforeRouting(
  AContext: TWebContext; var AHandled: Boolean);
var
  lCorrelationID: string;
begin
  lCorrelationID :=
    AContext.Request.Headers[CORRELATION_HEADER];
  if lCorrelationID.IsEmpty then
    lCorrelationID := TGUID.NewGuid.ToString;
  // Stash values on the per-request data bag so the after
  // hook can read them back.
  AContext.Data[CORRELATION_HEADER] := lCorrelationID;
  AContext.Data[STOPWATCH_KEY] :=
    TStopwatch.GetTimeStamp.ToString;
  AHandled := False;
end;

procedure TRequestTimingMiddleware.OnBeforeControllerAction(
  AContext: TWebContext;
  const AControllerQualifiedClassName: string;
  const AActionName: string; var AHandled: Boolean);
begin
  // Nothing to do here.
end;

procedure TRequestTimingMiddleware.OnAfterControllerAction(
  AContext: TWebContext;
  const AControllerQualifiedClassName: string;
  const AActionName: string; const AHandled: Boolean);
var
  lStartTicks: Int64;
  lElapsedMs: Int64;
begin
  lStartTicks := StrToInt64Def(
    AContext.Data[STOPWATCH_KEY], 0);
  lElapsedMs := Round(
    (TStopwatch.GetTimeStamp - lStartTicks) /
    TStopwatch.Frequency * 1000);
  AContext.Response.SetCustomHeader(CORRELATION_HEADER,
    AContext.Data[CORRELATION_HEADER]);
  AContext.Response.SetCustomHeader('X-Response-Time-ms',
    lElapsedMs.ToString);
end;

procedure TRequestTimingMiddleware.OnAfterRouting(
  AContext: TWebContext; const AHandled: Boolean);
begin
  // Nothing to do here.
end;

{ TLRUResponseCacheMiddleware }

constructor TLRUResponseCacheMiddleware.Create(
  const ACapacity: Integer);
begin
  inherited Create;
  fCache := TMVCLRUCache<TCachedResponse>.Create(ACapacity);
end;

destructor TLRUResponseCacheMiddleware.Destroy;
begin
  fCache.Free;
  inherited;
end;

function TLRUResponseCacheMiddleware.CacheKeyFor(
  AContext: TWebContext): string;
begin
  Result := AContext.Request.HTTPMethodAsString + ' ' +
    AContext.Request.PathInfo;
end;

procedure TLRUResponseCacheMiddleware.OnBeforeRouting(
  AContext: TWebContext; var AHandled: Boolean);
var
  lCached: TCachedResponse;
begin
  // Only cache GETs.
  if AContext.Request.HTTPMethod <> httpGET then
    Exit;
  fCache.Lock;
  try
    if fCache.TryGet(CacheKeyFor(AContext), lCached) then
    begin
      AContext.Response.StatusCode := HTTP_STATUS.OK;
      AContext.Response.ContentType := lCached.ContentType;
      AContext.Response.Content := lCached.Body;
      AContext.Response.SetCustomHeader('X-Cache', 'HIT');
      // Short-circuit: routing and the controller are skipped.
      AHandled := True;
    end;
  finally
    fCache.UnLock;
  end;
end;

procedure TLRUResponseCacheMiddleware.OnBeforeControllerAction(
  AContext: TWebContext;
  const AControllerQualifiedClassName: string;
  const AActionName: string; var AHandled: Boolean);
begin
  // Nothing to do here.
end;

procedure TLRUResponseCacheMiddleware.OnAfterControllerAction(
  AContext: TWebContext;
  const AControllerQualifiedClassName: string;
  const AActionName: string; const AHandled: Boolean);
var
  lCached: TCachedResponse;
begin
  if AContext.Request.HTTPMethod <> httpGET then
    Exit;
  if AContext.Response.StatusCode <> HTTP_STATUS.OK then
    Exit;
  AContext.Response.SetCustomHeader('X-Cache', 'MISS');
  lCached := TCachedResponse.Create;
  lCached.Body := AContext.Response.Content;
  lCached.ContentType := AContext.Response.ContentType;
  fCache.Lock;
  try
    fCache.Put(CacheKeyFor(AContext), lCached);
  finally
    fCache.UnLock;
  end;
end;

procedure TLRUResponseCacheMiddleware.OnAfterRouting(
  AContext: TWebContext; const AHandled: Boolean);
begin
  // Nothing to do here.
end;

end.
