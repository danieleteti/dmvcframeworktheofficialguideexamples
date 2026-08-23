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
  ReqMulti, // multipart/form-data parser; DMVC already links it, kept as documentation
  System.SysUtils,
  System.Classes,
  MVCFramework,
  MVCFramework.Commons;

type
  // Accepts a multipart/form-data upload and answers with a tiny JSON
  // summary describing what arrived. The action stays a Functional Action:
  // it returns an IMVCResponse that the framework serializes for me.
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

{ TSampleUploadController }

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
