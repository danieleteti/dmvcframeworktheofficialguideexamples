// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit SampleUploadControllerU;

interface

uses
  ReqMulti,
  System.SysUtils,
  System.Classes,
  MVCFramework,
  MVCFramework.Commons;

type
  [MVCPath('/api')]
  TSampleUploadController = class(TMVCController)
  public
    [MVCPath('/upload')]
    [MVCHTTPMethod([httpPOST])]
    function Upload: IMVCResponse;
  end;

implementation

uses
  JsonDataObjects;

function TSampleUploadController.Upload: IMVCResponse;
var
  LFileName: string;
  LSize: Int64;
  LSummary: TJSONObject;
begin
  if Context.Request.Files.Count <> 1 then
    Exit(BadRequestResponse('Exactly one file is expected'));

  LFileName := string(Context.Request.Files[0].FileName).Trim(['"']);
  LSize := Context.Request.Files[0].Stream.Size;

  LSummary := TJSONObject.Create;
  LSummary.S['fileName'] := LFileName;
  LSummary.L['size'] := LSize;
  Result := OkResponse(LSummary);
end;

end.
