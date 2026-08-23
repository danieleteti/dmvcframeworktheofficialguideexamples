unit Controller.ProductsU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  System.Generics.Collections,
  EntitiesU;

type
  [MVCDoc('Products controller demonstrating routing features')]
  [MVCPath('/products')]
  TProductsController = class(TMVCController)
  public
    [MVCDoc('Returns all products')]
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetProducts: TObjectList<TProduct>;

    [MVCDoc('Returns a product by ID')]
    [MVCPath('/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetProductByID(const id: Integer): TProduct;

    [MVCDoc('Creates a new product')]
    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    [MVCConsumes(TMVCMediaType.APPLICATION_JSON)]
    function CreateProduct(
      [MVCFromBody] const Product: TProduct): IMVCResponse;

    [MVCDoc('Updates a product')]
    [MVCPath('/($id)')]
    [MVCHTTPMethod([httpPUT])]
    [MVCConsumes(TMVCMediaType.APPLICATION_JSON)]
    function UpdateProduct(
      const id: Integer;
      [MVCFromBody] const Product: TProduct): IMVCResponse;

    [MVCDoc('Deletes a product')]
    [MVCPath('/($id)')]
    [MVCHTTPMethod([httpDELETE])]
    function DeleteProduct(const id: Integer): IMVCResponse;

    [MVCDoc('Returns products by category')]
    [MVCPath('/categories/($category)')]
    [MVCHTTPMethod([httpGET])]
    function GetProductsByCategory(
      const category: String): TObjectList<TProduct>;
  end;

implementation

uses
  System.SysUtils;

{ TProductsController }

function TProductsController.GetProducts: TObjectList<TProduct>;
begin
  Result := TObjectList<TProduct>.Create(True);

  var lProduct := TProduct.Create;
  lProduct.ID := 1;
  lProduct.Name := 'Delphi IDE';
  lProduct.Price := 2499.00;
  lProduct.Category := 'software';
  Result.Add(lProduct);

  lProduct := TProduct.Create;
  lProduct.ID := 2;
  lProduct.Name := 'RAD Server';
  lProduct.Price := 3999.00;
  lProduct.Category := 'software';
  Result.Add(lProduct);

  lProduct := TProduct.Create;
  lProduct.ID := 3;
  lProduct.Name := 'Delphi Programming Book';
  lProduct.Price := 49.99;
  lProduct.Category := 'books';
  Result.Add(lProduct);
end;

function TProductsController.GetProductByID(const id: Integer): TProduct;
begin
  Result := TProduct.Create;
  case id of
    1: begin
      Result.ID := 1;
      Result.Name := 'Delphi IDE';
      Result.Price := 2499.00;
      Result.Category := 'software';
    end;
    2: begin
      Result.ID := 2;
      Result.Name := 'RAD Server';
      Result.Price := 3999.00;
      Result.Category := 'software';
    end;
    3: begin
      Result.ID := 3;
      Result.Name := 'Delphi Programming Book';
      Result.Price := 49.99;
      Result.Category := 'books';
    end;
  else
    FreeAndNil(Result);
    raise EMVCException.Create(
      HTTP_STATUS.NotFound,
      'Product with ID ' + id.ToString + ' not found');
  end;
end;

function TProductsController.CreateProduct(
  const Product: TProduct): IMVCResponse;
begin
  if Product.Name.IsEmpty then
    Exit(BadRequestResponse('Name is required'));

  if Product.Price <= 0 then
    Exit(BadRequestResponse('Price must be greater than zero'));

  // Simulate saving to database (assign ID)
  Product.ID := Random(1000) + 100;

  // Return 201 Created with Location header
  Result := CreatedResponse(
    '/products/' + Product.ID.ToString,
    Product, False);
end;

function TProductsController.UpdateProduct(
  const id: Integer;
  const Product: TProduct): IMVCResponse;
begin
  if (id < 1) or (id > 3) then
    Exit(NotFoundResponse(
      'Product with ID ' + id.ToString + ' not found'));

  if Product.Name.IsEmpty then
    Exit(BadRequestResponse('Name is required'));

  Product.ID := id;
  Result := OKResponse(Product);
end;

function TProductsController.DeleteProduct(const id: Integer): IMVCResponse;
begin
  if (id < 1) or (id > 3) then
    Exit(NotFoundResponse(
      'Product with ID ' + id.ToString + ' not found'));

  Result := NoContentResponse;
end;

function TProductsController.GetProductsByCategory(
  const category: String): TObjectList<TProduct>;
begin
  Result := TObjectList<TProduct>.Create(True);

  if SameText(category, 'software') or SameText(category, 'all') then
  begin
    var lProduct := TProduct.Create;
    lProduct.ID := 1;
    lProduct.Name := 'Delphi IDE';
    lProduct.Price := 2499.00;
    lProduct.Category := 'software';
    Result.Add(lProduct);

    lProduct := TProduct.Create;
    lProduct.ID := 2;
    lProduct.Name := 'RAD Server';
    lProduct.Price := 3999.00;
    lProduct.Category := 'software';
    Result.Add(lProduct);
  end;

  if SameText(category, 'books') or SameText(category, 'all') then
  begin
    var lProduct := TProduct.Create;
    lProduct.ID := 3;
    lProduct.Name := 'Delphi Programming Book';
    lProduct.Price := 49.99;
    lProduct.Category := 'books';
    Result.Add(lProduct);
  end;
end;

end.
