// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.HealthU;

// A liveness/readiness endpoint for orchestrators and reverse proxies.
// GET /health returns 200 with a small JSON status document. It is a plain
// functional action: just return a record, the framework serializes it.

interface

uses
  MVCFramework, MVCFramework.Commons;

type
  THealthStatus = record
    Status: String;
    Version: String;
    UptimeSeconds: Int64;
  end;

  [MVCPath('/health')]
  THealthController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetHealth: THealthStatus;
  end;

implementation

uses
  System.SysUtils, System.DateUtils,
  MVCFramework.Serializer.Commons;

var
  gStartedAt: TDateTime;

function THealthController.GetHealth: THealthStatus;
begin
  Result.Status := 'ok';
  Result.Version := DMVCFRAMEWORK_VERSION;
  Result.UptimeSeconds :=
    SecondsBetween(Now, gStartedAt);
end;

initialization
  gStartedAt := Now;

end.
