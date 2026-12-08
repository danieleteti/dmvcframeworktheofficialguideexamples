// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit HTTPFilters.ClientVersionU;

interface

uses
  MVCFramework;

function MinClientVersionHTTPFilter(
  const AMinVersion: Integer): TMVCHTTPFilter;

implementation

uses
  System.SysUtils,
  MVCFramework.Commons;

function MinClientVersionHTTPFilter(
  const AMinVersion: Integer): TMVCHTTPFilter;
begin
  Result :=
    procedure(const AContext: TWebContext;
      const ANext: TMVCHTTPFilterNext)
    var
      lHeader: string;
    begin
      lHeader := AContext.Request.Headers['X-Client-Version'];
      if (lHeader <> '') and
        (StrToIntDef(lHeader, 0) < AMinVersion) then
        raise EMVCException.Create(426,
          Format('Client version %s is no longer supported, ' +
            'please upgrade to version %d or later',
            [lHeader, AMinVersion]));
      ANext();
    end;
end;

end.
