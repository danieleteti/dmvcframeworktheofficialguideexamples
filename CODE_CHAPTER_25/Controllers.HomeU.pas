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
  MVCFramework, MVCFramework.Commons, MVCFramework.Serializer.Commons, System.Generics.Collections;

type
  TClientAddress = record
    ClientIp: String;
    PeerIp: String;
  end;

  [MVCPath('/api')]
  THomeController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function Index: String;
    [MVCPath('/reversedstrings/($Value)')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function GetReversedString(const Value: String): String;
    [MVCPath('/client-address')]
    [MVCHTTPMethod([httpGET])]
    function GetClientAddress: TClientAddress;
    [MVCPath('/discount')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function GetDiscount: String;
  end;

implementation

uses
  System.StrUtils, System.SysUtils, MVCFramework.Logger;

function THomeController.Index: String;
begin
  Result := '<p>Hello <strong>DelphiMVCFramework</strong> World</p>' +
            '<p><small>dmvcframework-' + DMVCFRAMEWORK_VERSION + '</small></p>';
end;

function THomeController.GetReversedString(const Value: String): String;
begin
  Result := System.StrUtils.ReverseString(Value.Trim);
end;

function THomeController.GetClientAddress: TClientAddress;
begin
  Result.ClientIp := Context.Request.ClientIp;
  Result.PeerIp := Context.Request.PeerIp;
end;

function THomeController.GetDiscount: String;
begin
  Result := Context.Request.QueryStringParam('percent').ToInteger.ToString
    + '% off';
end;

end.
