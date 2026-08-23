// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.HomeU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  System.Generics.Collections;

type
  [MVCPath('/api')]
  THomeController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function Index: String;

    // A cheap endpoint, used to demonstrate rate limiting.
    [MVCPath('/ping')]
    [MVCHTTPMethod([httpGET])]
    function Ping: String;

    // An "expensive" GET, used to demonstrate the LRU
    // response cache. The artificial delay makes the cache
    // benefit obvious.
    [MVCPath('/report')]
    [MVCHTTPMethod([httpGET])]
    function GetReport: TObject;
  end;

implementation

uses
  System.SysUtils,
  System.DateUtils,
  System.Classes,
  System.JSON,
  MVCFramework.Logger;

function THomeController.Index: String;
begin
  Result :=
    '<p>Hello <strong>DelphiMVCFramework</strong> World</p>' +
    '<p><small>dmvcframework-' + DMVCFRAMEWORK_VERSION +
    '</small></p>';
end;

function THomeController.Ping: String;
begin
  Result := 'pong';
end;

function THomeController.GetReport: TObject;
var
  lResult: TJSONObject;
begin
  // Simulate an expensive computation (slow query,
  // aggregation, and so on).
  Sleep(1500);
  lResult := TJSONObject.Create;
  lResult.AddPair('report', 'expensive-result');
  lResult.AddPair('generatedAt',
    FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', Now));
  Result := lResult;
end;

end.
