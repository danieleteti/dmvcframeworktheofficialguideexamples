program LRUCacheDemo;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  MVCFramework.LRUCache;

type
  // The LRU cache owns its values and frees them on eviction
  // and on destruction, so we wrap our payload in a small object.
  TPage = class
  private
    fBody: string;
  public
    constructor Create(const Body: string);
    property Body: string read fBody;
  end;

constructor TPage.Create(const Body: string);
begin
  inherited Create;
  fBody := Body;
  Writeln('  [load] page "', fBody, '"');
end;

procedure Report(const Cache: TMVCLRUCache<TPage>; const Key: string);
var
  lPage: TPage;
begin
  if Cache.TryGet(Key, lPage) then
    Writeln('HIT  ', Key, ' -> ', lPage.Body)
  else
    Writeln('MISS ', Key);
end;

procedure GetOrLoad(const Cache: TMVCLRUCache<TPage>; const Key: string);
var
  lPage: TPage;
begin
  if Cache.TryGet(Key, lPage) then
    Writeln('HIT  ', Key)
  else
  begin
    Writeln('MISS ', Key, ' (loading)');
    Cache.Put(Key, TPage.Create('content-of-' + Key));
  end;
end;

begin
  var lCache := TMVCLRUCache<TPage>.Create(3);
  try
    Writeln('=== Capacity 3, fill it ===');
    GetOrLoad(lCache, 'A');
    GetOrLoad(lCache, 'B');
    GetOrLoad(lCache, 'C'); // most recent: [C, B, A]
    Writeln('Size now: ', lCache.Size);

    Writeln;
    Writeln('=== Touch A: it moves to the front (most recent) ===');
    Report(lCache, 'A'); // order becomes [A, B, C]

    Writeln;
    Writeln('=== Insert D: the tail (C, least recent) is evicted ===');
    GetOrLoad(lCache, 'D'); // [D, A, B], C dropped
    Writeln('Size now: ', lCache.Size);

    Writeln;
    Writeln('=== Probe everything ===');
    Report(lCache, 'A'); // recently touched, still here
    Report(lCache, 'B'); // still here
    Report(lCache, 'C'); // evicted
    Report(lCache, 'D'); // just inserted

    Writeln;
    Writeln('Done.');
  finally
    lCache.Free;
  end;
end.
