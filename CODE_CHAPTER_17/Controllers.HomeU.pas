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
  MVCFramework, MVCFramework.Commons, MVCFramework.Swagger.Commons;

type
  // This controller is intentionally hidden from the generated
  // documentation with MVCSwagIgnorePath.
  [MVCSwagIgnorePath]
  [MVCPath('/home')]
  THomeController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function Index: String;
  end;

implementation

uses
  System.SysUtils;

function THomeController.Index: String;
begin
  Result :=
    '<p>Ch16 Swagger Demo. The interactive documentation is ' +
    'at <a href="/swagger/index.html">/swagger</a>.</p>' +
    '<p><small>dmvcframework-' + DMVCFRAMEWORK_VERSION +
    '</small></p>';
end;

end.
