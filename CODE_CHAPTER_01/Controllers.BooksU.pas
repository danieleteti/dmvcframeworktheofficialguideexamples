// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.BooksU;

interface

uses
  System.Generics.Collections,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Swagger.Commons,
  Entities.BookU;

type
  [MVCPath('/api/books')]
  [MVCSWAGDefaultModel(TBook, 'Book', 'Books')]
  [MVCSWAGDefaultSummaryTags('Books')]
  TBooksController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    [MVCSwagSummary(TSwaggerConst.USE_DEFAULT_SUMMARY_TAGS, 'List books', 'getBooks')]
    [MVCSwagResponses(200, 'Success', SWAGUseDefaultControllerModel, True, True)]
    function GetAll: IMVCResponse;

    [MVCPath('/($ID:int)')]
    [MVCHTTPMethod([httpGET])]
    [MVCSwagSummary(TSwaggerConst.USE_DEFAULT_SUMMARY_TAGS, 'Get one', 'getBook')]
    [MVCSwagResponses(200, 'Success', SWAGUseDefaultControllerModel, False, True)]
    [MVCSwagResponses(404, 'Not found')]
    function GetByID(ID: Integer): IMVCResponse;

    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    [MVCSwagSummary(TSwaggerConst.USE_DEFAULT_SUMMARY_TAGS, 'Create', 'createBook')]
    [MVCSwagParam(plBody, 'Item', 'The item to create', SWAGUseDefaultControllerModel)]
    [MVCSwagResponses(201, 'Created')]
    [MVCSwagResponses(422, 'Validation failed')]
    function CreateItem([MVCFromBody] Item: TBook): IMVCResponse;

    [MVCPath('/($ID:int)')]
    [MVCHTTPMethod([httpPUT])]
    [MVCSwagSummary(TSwaggerConst.USE_DEFAULT_SUMMARY_TAGS, 'Update', 'updateBook')]
    [MVCSwagParam(plBody, 'Item', 'The new data', SWAGUseDefaultControllerModel)]
    [MVCSwagResponses(204, 'Updated')]
    [MVCSwagResponses(422, 'Validation failed')]
    function UpdateItem(ID: Integer; [MVCFromBody] Item: TBook): IMVCResponse;

    [MVCPath('/($ID:int)')]
    [MVCHTTPMethod([httpDELETE])]
    [MVCSwagSummary(TSwaggerConst.USE_DEFAULT_SUMMARY_TAGS, 'Delete', 'deleteBook')]
    [MVCSwagResponses(204, 'Deleted')]
    function DeleteItem(ID: Integer): IMVCResponse;
  end;

implementation

uses
  System.SysUtils;
function TBooksController.GetAll: IMVCResponse;
begin
  Result := OkResponse(TObjectList<TBook>.Create(True));
end;

function TBooksController.GetByID(ID: Integer): IMVCResponse;
begin
  Result := NotFoundResponse;
end;

function TBooksController.CreateItem(Item: TBook): IMVCResponse;
begin
  Result := CreatedResponse;
end;

function TBooksController.UpdateItem(ID: Integer; Item: TBook): IMVCResponse;
begin
  Result := NoContentResponse;
end;

function TBooksController.DeleteItem(ID: Integer): IMVCResponse;
begin
  Result := NoContentResponse;
end;

end.
