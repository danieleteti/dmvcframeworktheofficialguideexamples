// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit HTTPFilters.ResponseCacheU;

interface

uses
  MVCFramework;

function ResponseCacheHTTPFilter(const APaths: TArray<string>;
  const ACapacity: Integer = 128): TMVCHTTPFilter;

implementation

uses
  System.SysUtils,
  System.Classes,
  MVCFramework.Commons,
  MVCFramework.LRUCache;

type
  TCachedResponse = class
  public
    Body: TBytes;
    ContentType: string;
  end;

  IResponseCache = interface
    ['{6F0E8B53-1C55-4C59-9D7E-4B0C2C7F3A11}']
    function Cache: TMVCLRUCache<TCachedResponse>;
  end;

  TResponseCache = class(TInterfacedObject, IResponseCache)
  private
    fCache: TMVCLRUCache<TCachedResponse>;
  public
    constructor Create(const ACapacity: Integer);
    destructor Destroy; override;
    function Cache: TMVCLRUCache<TCachedResponse>;
  end;

constructor TResponseCache.Create(const ACapacity: Integer);
begin
  inherited Create;
  fCache := TMVCLRUCache<TCachedResponse>.Create(ACapacity);
end;

destructor TResponseCache.Destroy;
begin
  fCache.Free;
  inherited;
end;

function TResponseCache.Cache: TMVCLRUCache<TCachedResponse>;
begin
  Result := fCache;
end;

function IsCachedPath(const APaths: TArray<string>;
  const APath: string): Boolean;
var
  lPath: string;
begin
  for lPath in APaths do
    if SameText(lPath, APath) then
      Exit(True);
  Result := False;
end;

function ResponseCacheHTTPFilter(const APaths: TArray<string>;
  const ACapacity: Integer): TMVCHTTPFilter;
var
  lHolder: IResponseCache;
begin
  lHolder := TResponseCache.Create(ACapacity);
  Result :=
    procedure(const AContext: TWebContext;
      const ANext: TMVCHTTPFilterNext)
    var
      lKey: string;
      lCached: TCachedResponse;
      lStream: TStream;
    begin
      if (AContext.Request.HTTPMethod <> httpGET) or
        not IsCachedPath(APaths, AContext.Request.PathInfo) then
      begin
        ANext();
        Exit;
      end;
      lKey := AContext.Request.PathInfo;

      lHolder.Cache.Lock;
      try
        if lHolder.Cache.TryGet(lKey, lCached) then
        begin
          AContext.Response.StatusCode := HTTP_STATUS.OK;
          AContext.Response.SetContentStream(
            TBytesStream.Create(Copy(lCached.Body)),
            lCached.ContentType);
          AContext.Response.SetCustomHeader('X-Cache', 'HIT');
          Exit;
        end;
      finally
        lHolder.Cache.UnLock;
      end;

      ANext();
      lStream := AContext.Response.ContentStream;
      if (AContext.Response.StatusCode <> HTTP_STATUS.OK) or
        (lStream = nil) or
        AContext.Response.GetCustomHeader('Cache-Control')
          .Contains('no-store') then
        Exit;
      lCached := TCachedResponse.Create;
      SetLength(lCached.Body, lStream.Size);
      lStream.Position := 0;
      lStream.ReadBuffer(lCached.Body, Length(lCached.Body));
      lStream.Position := 0;
      lCached.ContentType := AContext.Response.ContentType;
      lHolder.Cache.Put(lKey, lCached);
      AContext.Response.SetCustomHeader('X-Cache', 'MISS');
    end;
end;

end.
