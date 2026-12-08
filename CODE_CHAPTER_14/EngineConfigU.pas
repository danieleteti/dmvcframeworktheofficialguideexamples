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
  System.SysUtils,
  System.IOUtils,
  System.JSON,
  MVCFramework.Commons,
  MVCFramework.DotEnv,
  MVCFramework.Logger,
  MVCFramework.Filters,
  Controllers.HomeU,
  Bundles.RequestAuditU,
  HTTPFilters.APISecurityHeadersU,
  HTTPFilters.ClientVersionU,
  HTTPFilters.ResponseCacheU,
  EndpointFilters.DisabledActionsU;

function ListFromEnv(const AKey: string): TArray<string>;
begin
  Result := dotEnv.Env(AKey, '').Split([','],
    TStringSplitOptions.ExcludeEmpty);
end;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lRateLimit: TMVCRateLimitOptions;
begin

  AEngine.Use(RequestAuditBundle('X-Correlation-ID'));

  AEngine.Use(AnalyticsHTTPFilter());

  if dotEnv.Env('trace.enabled', False) then
    AEngine.Use(TraceHTTPFilter(1024, 'trace'));

  AEngine.Use(AllowedHostHTTPFilter(ListFromEnv('server.allowed_hosts')));
  if Length(ListFromEnv('security.blocked_ips')) > 0 then
    AEngine.Use(IPBlockHTTPFilter(ListFromEnv('security.blocked_ips')));

  AEngine.Use(CORSHTTPFilter(
    dotEnv.Env('cors.allowed_origins', '*'),
    False,
    'X-Correlation-ID,X-Response-Time-ms'));

  AEngine.Use(APISecurityHeadersHTTPFilter());

  lRateLimit := TMVCRateLimitOptions.Default;
  lRateLimit.MaxRequests := 5;
  lRateLimit.WindowSeconds := 10;
  lRateLimit.ExcludedPaths := ['/static'];
  lRateLimit.OnExceeded :=
    procedure(const AContext: TWebContext; const AKey: string;
      const ALimit, AWindowSeconds: Integer)
    begin
      LogW(Format('Rate limit hit: key=%s limit=%d/%ds',
        [AKey, ALimit, AWindowSeconds]));
    end;
  AEngine.Use(RateLimitHTTPFilter(lRateLimit));

  AEngine.Use(MinClientVersionHTTPFilter(
    dotEnv.Env('client.min_version', 3)));

  AEngine.Use(ETagHTTPFilter());
  AEngine.Use(CompressionHTTPFilter());

  AEngine.Use(RedirectHTTPFilter(['/api/v1/ping'], '/api/ping',
    rdkPermanent));

  AEngine.Use(FileServerBundle('/static',
    TPath.Combine(AppPath, 'www')));

  AEngine.Use(ResponseCacheHTTPFilter(['/api/report']));

  AEngine.Use(DisabledActionsEndpointFilter(
    ListFromEnv('features.disabled_actions')));

  AEngine.SetExceptionHandler(
    procedure(E: Exception; SelectedController: TMVCController;
      WebContext: TWebContext; var Handled: Boolean)
    var
      lStatus: Integer;
      lError: TJSONObject;
    begin
      if E is EMVCException then
        lStatus := EMVCException(E).HTTPStatusCode
      else if E is EBookNotFound then
        lStatus := HTTP_STATUS.NotFound
      else
        Exit;
      lError := TJSONObject.Create;
      try
        lError.AddPair('status', TJSONNumber.Create(lStatus));
        lError.AddPair('error', E.Message);
        WebContext.Response.StatusCode := lStatus;
        WebContext.Response.ContentType :=
          TMVCMediaType.APPLICATION_JSON;
        WebContext.Response.Content := lError.ToJSON;
      finally
        lError.Free;
      end;
      Handled := True;
    end);

  AEngine.AddController(THomeController);
end;

end.
