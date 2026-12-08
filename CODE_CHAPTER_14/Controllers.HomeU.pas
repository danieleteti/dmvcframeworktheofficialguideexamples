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
  System.SysUtils,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  System.Generics.Collections;

type
  EBookNotFound = class(Exception);

  [MVCPath('/api')]
  THomeController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function Index: String;

    [MVCPath('/ping')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function Ping: String;

    [MVCPath('/catalog')]
    [MVCHTTPMethod([httpGET])]
    function GetCatalog: TMVCStringDictionary;

    [MVCPath('/books/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetBook(ID: Integer): TMVCStringDictionary;

    [MVCPath('/report')]
    [MVCHTTPMethod([httpGET])]
    function GetReport: TObject;

    [MVCPath('/client-address')]
    [MVCHTTPMethod([httpGET])]
    function GetClientAddress: TMVCStringDictionary;
  end;

implementation

uses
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

function THomeController.GetCatalog: TMVCStringDictionary;
var
  I: Integer;
begin
  Result := TMVCStringDictionary.Create;
  for I := 1 to 40 do
    Result.Add(Format('book%.2d', [I]),
      Format('Title of the book number %d of the catalog', [I]));
end;

function THomeController.GetBook(ID: Integer): TMVCStringDictionary;
begin
  if (ID < 1) or (ID > 40) then
    raise EBookNotFound.CreateFmt('Book %d is not in the catalog', [ID]);
  Result := StrDict(['id', 'title'],
    [ID.ToString,
     Format('Title of the book number %d of the catalog', [ID])]);
end;

function THomeController.GetReport: TObject;
var
  lResult: TJSONObject;
begin
  Sleep(1500);
  lResult := TJSONObject.Create;
  lResult.AddPair('report', 'expensive-result');
  lResult.AddPair('generatedAt',
    FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', Now));
  Result := lResult;
end;

function THomeController.GetClientAddress: TMVCStringDictionary;
begin
  Context.Response.SetCustomHeader('Cache-Control', 'no-store');
  Result := StrDict(
    ['clientIp', 'peerIp'],
    [Context.Request.ClientIp, Context.Request.PeerIp]);
end;

end.
