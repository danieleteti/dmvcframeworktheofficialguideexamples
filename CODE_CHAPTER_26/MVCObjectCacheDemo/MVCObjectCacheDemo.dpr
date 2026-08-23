program MVCObjectCacheDemo;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  System.Rtti,
  System.DateUtils,
  System.Classes,
  MVCFramework.Cache;

const
  // Time-to-live for our cached entries.
  TTL_SECONDS = 2;

function FetchExchangeRate(const Pair: string): Double;
begin
  // Pretend this is a slow remote call.
  Writeln('  [backend] computing rate for ', Pair);
  Sleep(100);
  Result := 1.0825;
end;

// Look the value up in the cache. If it is missing OR older than
// the TTL, recompute it and store it again with a fresh timestamp.
function GetRateCached(const Cache: TMVCCache; const Pair: string): Double;
var
  lItem: TMVCCacheItem;
  lAgeSeconds: Int64;
begin
  if Cache.ContainsItem(Pair, lItem) then
  begin
    lAgeSeconds := SecondsBetween(Now, lItem.TimeStamp);
    if lAgeSeconds <= TTL_SECONDS then
    begin
      Writeln('HIT  ', Pair, ' (age ', lAgeSeconds, 's)');
      Exit(lItem.Value.AsExtended);
    end;
    Writeln('STALE ', Pair, ' (age ', lAgeSeconds, 's) -> refresh');
  end
  else
    Writeln('MISS ', Pair);

  Result := FetchExchangeRate(Pair);
  Cache.SetValue(Pair, Result);
end;

begin
  var lCache := TMVCCache.Create;
  try
    Writeln('=== TTL = ', TTL_SECONDS, ' seconds ===');

    Writeln('Rate: ', GetRateCached(lCache, 'EUR/USD'):0:4);
    Writeln('Rate: ', GetRateCached(lCache, 'EUR/USD'):0:4);

    Writeln;
    Writeln('Sleeping past the TTL...');
    Sleep((TTL_SECONDS + 1) * 1000);

    Writeln('Rate: ', GetRateCached(lCache, 'EUR/USD'):0:4);

    Writeln;
    Writeln('The process-wide singleton is also available:');
    TMVCCacheSingleton.Instance.SetValue('greeting',
      'hello from the singleton');
    var lValue: TValue;
    if TMVCCacheSingleton.Instance.Contains('greeting', lValue) then
      Writeln('  singleton["greeting"] = ', lValue.AsString);

    Writeln;
    Writeln('Done.');
  finally
    lCache.Free;
  end;
end.
