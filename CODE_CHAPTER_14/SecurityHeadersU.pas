// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit SecurityHeadersU;

// A richer set of response security headers than the two the built-in
// TMVCSecurityHeadersMiddleware / SecurityHeaders filter set. It is
// offered in BOTH shapes so you can pick whichever your engine uses:
//
//   * TAPISecurityHeadersMiddleware  - the classic IMVCMiddleware class,
//                                       added with AEngine.AddMiddleware.
//   * APISecurityHeaders             - a TMVCHTTPFilter, added with
//                                       AEngine.UseHTTPFilter (the idiom
//                                       the Minimal API uses).
//
// Both stamp the same headers. Keeping the actual values in one shared
// routine (ApplyAPISecurityHeaders) means the two forms can never drift.

interface

uses
  MVCFramework,
  MVCFramework.MinimalAPI;

type
  // Custom security-headers middleware (classic IMVCMiddleware form).
  TAPISecurityHeadersMiddleware = class(TInterfacedObject,
    IMVCMiddleware)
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

// Custom security-headers HTTP filter (Minimal API form). Equivalent
// to TAPISecurityHeadersMiddleware, attached engine-wide via
// AEngine.UseHTTPFilter(APISecurityHeaders).
function APISecurityHeaders: TMVCHTTPFilter;

implementation

// Single source of truth for the header set. Both the middleware and
// the filter call this, so they can never disagree.
procedure ApplyAPISecurityHeaders(AContext: TWebContext);
begin
  // The two the built-ins also set.
  AContext.Response.SetCustomHeader(
    'X-XSS-Protection', '1; mode=block');
  AContext.Response.SetCustomHeader(
    'X-Content-Type-Options', 'nosniff');
  // Force TLS for a year on this host and its subdomains. Only
  // meaningful over HTTPS (see Chapter 23).
  AContext.Response.SetCustomHeader(
    'Strict-Transport-Security',
    'max-age=31536000; includeSubDomains');
  // Forbid framing entirely: defeats clickjacking.
  AContext.Response.SetCustomHeader('X-Frame-Options', 'DENY');
  // Do not leak the requesting URL to other origins.
  AContext.Response.SetCustomHeader(
    'Referrer-Policy', 'no-referrer');
  // A pure JSON API loads nothing, so lock everything down.
  AContext.Response.SetCustomHeader(
    'Content-Security-Policy', 'default-src ''none''');
end;

{ TAPISecurityHeadersMiddleware }

procedure TAPISecurityHeadersMiddleware.OnBeforeRouting(
  AContext: TWebContext; var AHandled: Boolean);
begin
  ApplyAPISecurityHeaders(AContext);
end;

procedure TAPISecurityHeadersMiddleware.OnBeforeControllerAction(
  AContext: TWebContext;
  const AControllerQualifiedClassName: string;
  const AActionName: string; var AHandled: Boolean);
begin
  // Nothing to do here.
end;

procedure TAPISecurityHeadersMiddleware.OnAfterControllerAction(
  AContext: TWebContext;
  const AControllerQualifiedClassName: string;
  const AActionName: string; const AHandled: Boolean);
begin
  // Nothing to do here.
end;

procedure TAPISecurityHeadersMiddleware.OnAfterRouting(
  AContext: TWebContext; const AHandled: Boolean);
begin
  // Nothing to do here.
end;

{ APISecurityHeaders filter }

function APISecurityHeaders: TMVCHTTPFilter;
begin
  Result :=
    procedure (const AContext: TWebContext;
               const ANext: TMVCHTTPFilterNext)
    begin
      ApplyAPISecurityHeaders(AContext);
      ANext();
    end;
end;

end.
