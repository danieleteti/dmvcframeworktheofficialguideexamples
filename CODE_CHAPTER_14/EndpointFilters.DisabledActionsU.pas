// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit EndpointFilters.DisabledActionsU;

interface

uses
  MVCFramework;

function DisabledActionsEndpointFilter(
  const AQualifiedActionNames: TArray<string>): TMVCEndpointFilter;

implementation

uses
  System.SysUtils,
  MVCFramework.Commons;

function DisabledActionsEndpointFilter(
  const AQualifiedActionNames: TArray<string>): TMVCEndpointFilter;
begin
  Result :=
    function(const AContext: TWebContext;
      const ANext: TMVCEndpointFilterNext): IMVCResponse
    var
      lName: string;
    begin
      for lName in AQualifiedActionNames do
        if SameText(lName.Trim, AContext.ActionQualifiedName) then
          Exit(Status(HTTP_STATUS.ServiceUnavailable,
            'This endpoint is temporarily disabled'));
      Result := ANext();
    end;
end;

end.
