// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************
//
// Shared controller for Chapter 23. The SAME controller is served by all
// four server variants (Indy direct, WebBroker, HTTP.sys, HTTPS); only the
// entry point and the server-factory wiring differ between them.

unit Controllers.PingU;

interface

uses
  MVCFramework, MVCFramework.Commons,
  MVCFramework.Serializer.Commons;

type
  TPingResponse = record
    Status: String;
    Engine: String;
    Version: String;
  end;

  [MVCPath('/api')]
  TPingController = class(TMVCController)
  public
    [MVCPath('/ping')]
    [MVCHTTPMethod([httpGET])]
    function Ping: TPingResponse;
  end;

implementation

uses
  System.SysUtils;

function TPingController.Ping: TPingResponse;
begin
  Result.Status := 'ok';
  Result.Engine := Config[TMVCConfigKey.ServerName];
  Result.Version := DMVCFRAMEWORK_VERSION;
end;

end.
