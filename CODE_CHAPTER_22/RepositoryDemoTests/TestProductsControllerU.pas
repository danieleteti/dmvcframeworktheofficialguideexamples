// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit TestProductsControllerU;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TProductsControllerTests = class
  public
    [Test]
    procedure GetProducts_ReturnsAllFromRepository;
    [Test]
    procedure GetProductByID_ReturnsTheRequestedProduct;
    [Test]
    procedure DeleteProduct_RemovesItFromRepository;
  end;

implementation

uses
  System.SysUtils,
  System.Generics.Collections,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Repository,
  EntitiesU,
  MockRepositoryU,
  RepositoryU,
  Controllers.ProductsU;

function NewProduct(const Desc: string; const Price: Currency;
  const Stock: Integer): TProduct;
begin
  Result := TProduct.Create;
  Result.Description := Desc;
  Result.Price := Price;
  Result.Stock := Stock;
end;

// The controller needs an IProductRepository too; for these tests
// a real one is never touched, so a nil-backed stub is enough.
function NewControllerWith(
  const Repo: IMVCRepository<TProduct>): TProductsController;
begin
  Result := TProductsController.Create(Repo, nil);
end;

procedure TProductsControllerTests.GetProducts_ReturnsAllFromRepository;
var
  lMock: IMVCRepository<TProduct>;
  lController: TProductsController;
  lResponse: IMVCResponse;
  lList: TObjectList<TProduct>;
begin
  lMock := TMockProductRepository.Create;
  lMock.Insert(NewProduct('Shield', 1200, 3));
  lMock.Insert(NewProduct('Reactor', 999, 8));

  lController := NewControllerWith(lMock);
  try
    lResponse := lController.GetProducts;
    Assert.AreEqual(HTTP_STATUS.OK, lResponse.StatusCode);
    lList := lResponse.Data as TObjectList<TProduct>;
    Assert.AreEqual(2, lList.Count);
    Assert.AreEqual('Shield', lList[0].Description);
  finally
    lController.Free;
  end;
end;

procedure TProductsControllerTests.GetProductByID_ReturnsTheRequestedProduct;
var
  lMock: IMVCRepository<TProduct>;
  lController: TProductsController;
  lResponse: IMVCResponse;
  lProduct: TProduct;
begin
  lMock := TMockProductRepository.Create;
  lMock.Insert(NewProduct('Shield', 1200, 3));
  lMock.Insert(NewProduct('Reactor', 999, 8));

  lController := NewControllerWith(lMock);
  try
    lResponse := lController.GetProductByID(2);
    Assert.AreEqual(HTTP_STATUS.OK, lResponse.StatusCode);
    lProduct := lResponse.Data as TProduct;
    Assert.AreEqual('Reactor', lProduct.Description);
  finally
    lController.Free;
  end;
end;

procedure TProductsControllerTests.DeleteProduct_RemovesItFromRepository;
var
  lMock: IMVCRepository<TProduct>;
  lController: TProductsController;
  lResponse: IMVCResponse;
begin
  lMock := TMockProductRepository.Create;
  lMock.Insert(NewProduct('Shield', 1200, 3));

  lController := NewControllerWith(lMock);
  try
    lResponse := lController.DeleteProduct(1);
    Assert.AreEqual(HTTP_STATUS.NoContent, lResponse.StatusCode);
    Assert.AreEqual(Int64(0), lMock.Count);
  finally
    lController.Free;
  end;
end;

initialization

TDUnitX.RegisterTestFixture(TProductsControllerTests);

end.
