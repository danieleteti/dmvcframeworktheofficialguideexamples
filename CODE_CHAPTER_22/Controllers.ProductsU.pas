// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.ProductsU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Repository,
  System.Generics.Collections,
  RepositoryU,
  EntitiesU;

type
  [MVCPath('/api/products')]
  TProductsController = class(TMVCController)
  protected
    fProducts: IMVCRepository<TProduct>;
    fProductRepo: IProductRepository;
  public
    [MVCInject]
    constructor Create(
      Products: IMVCRepository<TProduct>;
      ProductRepo: IProductRepository); reintroduce;

    [MVCPath]
    [MVCHTTPMethods([httpGET])]
    function GetProducts: IMVCResponse;

    [MVCPath('/($ID)')]
    [MVCHTTPMethods([httpGET])]
    function GetProductByID(const ID: Integer): IMVCResponse;

    [MVCPath]
    [MVCHTTPMethods([httpPOST])]
    function CreateProduct(
      [MVCFromBody] const Product: TProduct): IMVCResponse;

    [MVCPath('/($ID)')]
    [MVCHTTPMethods([httpPUT])]
    function UpdateProduct(
      const ID: Integer;
      [MVCFromBody] const Product: TProduct): IMVCResponse;

    [MVCPath('/($ID)')]
    [MVCHTTPMethods([httpDELETE])]
    function DeleteProduct(const ID: Integer): IMVCResponse;

    [MVCPath('/search')]
    [MVCHTTPMethods([httpGET])]
    function SearchProducts(
      [MVCFromQueryString('rql', '')] const RQL: string)
      : IMVCResponse;

    [MVCPath('/affordable')]
    [MVCHTTPMethods([httpGET])]
    function GetAffordable(
      [MVCFromQueryString('max', '100')] const MaxPrice: Currency)
      : IMVCResponse;

    [MVCPath('/lowstock')]
    [MVCHTTPMethods([httpGET])]
    function GetLowStock(
      [MVCFromQueryString('threshold', '5')]
      const Threshold: Integer): IMVCResponse;

    [MVCPath('/restock')]
    [MVCHTTPMethods([httpPOST])]
    function Restock(
      [MVCFromBody] const Products: TObjectList<TProduct>)
      : IMVCResponse;
  end;

implementation

uses
  Data.DB,
  System.SysUtils,
  MVCFramework.ActiveRecord;

constructor TProductsController.Create(
  Products: IMVCRepository<TProduct>;
  ProductRepo: IProductRepository);
begin
  inherited Create;
  fProducts := Products;
  fProductRepo := ProductRepo;
end;

function TProductsController.GetProducts: IMVCResponse;
begin
  Result := OKResponse(fProducts.GetAll);
end;

function TProductsController.GetProductByID(
  const ID: Integer): IMVCResponse;
begin
  Result := OKResponse(fProducts.GetByPK(ID));
end;

function TProductsController.CreateProduct(
  const Product: TProduct): IMVCResponse;
begin
  fProducts.Insert(Product);
  Result := CreatedResponse(
    '/api/products/' + Product.ID.Value.ToString);
end;

function TProductsController.UpdateProduct(
  const ID: Integer;
  const Product: TProduct): IMVCResponse;
begin
  Product.ID := ID;
  fProducts.Update(Product);
  Result := NoContentResponse;
end;

function TProductsController.DeleteProduct(
  const ID: Integer): IMVCResponse;
begin
  var lProduct := ToFree<TProduct>(fProducts.GetByPK(ID));
  fProducts.Delete(lProduct);
  Result := NoContentResponse;
end;

function TProductsController.SearchProducts(
  const RQL: string): IMVCResponse;
begin
  Result := OKResponse(fProducts.SelectRQL(RQL, 100));
end;

function TProductsController.GetAffordable(
  const MaxPrice: Currency): IMVCResponse;
begin
  Result := OKResponse(fProductRepo.FindAffordable(MaxPrice));
end;

function TProductsController.GetLowStock(
  const Threshold: Integer): IMVCResponse;
begin
  Result := OKResponse(
    fProducts.SelectByNamedQuery('low_stock',
      [Threshold], [ftInteger]));
end;

function TProductsController.Restock(
  const Products: TObjectList<TProduct>): IMVCResponse;
begin
  begin
    var lTx := TMVCRepository.UseTransactionContext;
    for var lProduct in Products do
    begin
      if lProduct.Stock < 0 then
        raise EMVCException.Create(HTTP_STATUS.BadRequest,
          'Stock cannot be negative');
      fProducts.Insert(lProduct);
    end;
  end;
  Result := CreatedResponse('', 'restocked');
end;

end.
