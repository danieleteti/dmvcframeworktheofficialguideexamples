// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit HTTPFilters.APISecurityHeadersU;

interface

uses
  MVCFramework;

function APISecurityHeadersHTTPFilter: TMVCHTTPFilter;

implementation

function APISecurityHeadersHTTPFilter: TMVCHTTPFilter;
begin
  Result :=
    procedure(const AContext: TWebContext;
      const ANext: TMVCHTTPFilterNext)
    begin
      AContext.Response.SetCustomHeader('X-XSS-Protection', '0');
      AContext.Response.SetCustomHeader(
        'X-Content-Type-Options', 'nosniff');
      AContext.Response.SetCustomHeader(
        'Strict-Transport-Security',
        'max-age=31536000; includeSubDomains');
      AContext.Response.SetCustomHeader('X-Frame-Options', 'DENY');
      AContext.Response.SetCustomHeader(
        'Referrer-Policy', 'no-referrer');
      AContext.Response.SetCustomHeader(
        'Content-Security-Policy', 'default-src ''none''');
      ANext();
    end;
end;

end.
