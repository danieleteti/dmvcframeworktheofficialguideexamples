// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit EngineConfigU;

interface

uses
  MVCFramework;

procedure ConfigureEngine(AEngine: TMVCEngine);

implementation

uses
  Controllers.HomeU,
  MiddlewaresU,
  SecurityHeadersU,
  System.SysUtils,
  System.IOUtils,
  MVCFramework.Commons,
  MVCFramework.Logger,
  MVCFramework.Filters,
  MVCFramework.Middleware.CORS,
  MVCFramework.Middleware.Compression,
  MVCFramework.Middleware.RangeMedia,
  MVCFramework.Middleware.SecurityHeaders,
  MVCFramework.Middleware.StaticFiles,
  MVCFramework.Middleware.Analytics,
  MVCFramework.Middleware.RateLimit;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lRateLimit: TMVCRateLimitMiddleware;
begin
  // The order of AddMiddleware calls IS the execution order
  // of the OnBeforeRouting hooks. The OnAfterControllerAction
  // hooks then fire in reverse. See the chapter for details.

  // 1) CORS: answers browser preflight (OPTIONS) requests and
  //    adds the Access-Control-* headers. '*' is fine for a
  //    demo; lock it down to your real origins in production.
  AEngine.AddMiddleware(TMVCCORSMiddleware.Create('*'));

  // 2) Compression: gzip/deflate the response body when the
  //    client advertises Accept-Encoding and the payload is
  //    larger than the threshold (1 KB by default).
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);

  // 2b) Security headers. The framework ships two equivalent
  //     forms that both set only X-XSS-Protection and
  //     X-Content-Type-Options:
  //
  //       AEngine.AddMiddleware(
  //         TMVCSecurityHeadersMiddleware.Create);
  //       AEngine.UseHTTPFilter(SecurityHeaders);
  //
  //     A real API wants more, so this demo wires our richer
  //     custom middleware instead (HSTS, X-Frame-Options,
  //     Referrer-Policy, a locked-down CSP, plus the two
  //     built-in ones). The equivalent filter form is:
  //
  //       AEngine.UseHTTPFilter(APISecurityHeaders);
  AEngine.AddMiddleware(TAPISecurityHeadersMiddleware.Create);

  // 3) Static files: map the URL prefix /static to the
  //    .\www folder next to the executable.
  AEngine.AddMiddleware(
    TMVCStaticFilesMiddleware.Create(
      '/static',                       // URL prefix
      TPath.Combine(AppPath, 'www'),   // document root
      'index.html',                    // index document
      False                            // SPA fallback off
    ));

  // 4) Rate limiting (in-memory): a deliberately low limit so
  //    it is easy to trip from curl/Bruno. Five requests per
  //    ten seconds, per client IP. For multi-instance
  //    deployments use the Redis-backed storage instead (see
  //    the chapter and README).
  lRateLimit := TMVCRateLimitMiddleware.Create(
    5,            // max requests
    10,           // window in seconds
    rlkIPAddress  // key by client IP
  );
  lRateLimit.AddExcludedPath('/static');
  lRateLimit.AddExcludedPath('/media');
  lRateLimit.SetOnRateLimitExceeded(
    procedure(const AContext: TWebContext; const AKey: string;
      const ALimit: Integer; const AWindowSeconds: Integer)
    begin
      LogW(Format(
        'Rate limit hit: key=%s limit=%d/%ds',
        [AKey, ALimit, AWindowSeconds]));
    end);
  AEngine.AddMiddleware(lRateLimit);

  // 5) LRU response cache (custom): caches expensive GETs and
  //    short-circuits the pipeline on a hit.
  AEngine.AddMiddleware(TLRUResponseCacheMiddleware.Create(128));

  // 6) Request log (Analytics middleware): writes one CSV row
  //    per request. This is the DBLogger idea applied to a
  //    file sink; swap the appender for a DB appender to
  //    persist into a table.
  AEngine.AddMiddleware(
    TMVCAnalyticsMiddleware.Create(GetAnalyticsDefaultLogger));

  // 7) Range requests over a media folder. The static-files middleware
  //    serves whole files; this one answers a Range header with 206 and
  //    the requested slice, which is what makes an <audio> or <video>
  //    element seekable and a large download resumable.
  AEngine.AddMiddleware(
    UseRangeMediaMiddleware('/media', 'www/media'));

  // 8) Our own timing/correlation-id middleware, innermost so
  //    it brackets the controller action tightly.
  AEngine.AddMiddleware(TRequestTimingMiddleware.Create);

  // Controllers
  AEngine.AddController(THomeController);
end;

end.
