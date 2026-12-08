unit Controller.DemoU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  System.Generics.Collections,
  System.JSON,
  Data.DB,
  FireDAC.Comp.Client,
  ServicesU,
  EntitiesU,
  RecordsU;

type
  [MVCDoc('Demonstrates all Functional Action return types')]
  [MVCPath('/api')]
  TFunctionalActionsController = class(TMVCController)
  public

    [MVCDoc('Returns a simple string')]
    [MVCPath('/string')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function GetString: String;

    [MVCDoc('Returns an integer value')]
    [MVCPath('/integer')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function GetInteger: Integer;

    [MVCDoc('Returns a boolean value')]
    [MVCPath('/boolean')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function GetBoolean: Boolean;

    [MVCDoc('Returns a floating point value')]
    [MVCPath('/float')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function GetFloat: Double;

    [MVCDoc('Returns a single record (TServerInfo)')]
    [MVCPath('/server/info')]
    [MVCHTTPMethod([httpGET])]
    function GetServerInfo: TServerInfo;

    [MVCDoc('Returns an API status record')]
    [MVCPath('/status')]
    [MVCHTTPMethod([httpGET])]
    function GetAPIStatus: TAPIStatus;

    [MVCDoc('Returns an array of customer summaries')]
    [MVCPath('/customers/summary')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomerSummaries: TArray<TCustomerSummary>;

    [MVCDoc('Returns an array of product categories')]
    [MVCPath('/categories')]
    [MVCHTTPMethod([httpGET])]
    function GetCategories: TArray<TProductCategory>;

    [MVCDoc('Returns a single customer object')]
    [MVCPath('/customers/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomer(const id: Integer): TCustomer;

    [MVCDoc('Returns a single product object')]
    [MVCPath('/products/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetProduct(const id: Integer): TProduct;

    [MVCDoc('Returns all customers')]
    [MVCPath('/customers')]
    [MVCHTTPMethod([httpGET])]
    function GetAllCustomers: TObjectList<TCustomer>;

    [MVCDoc('Returns all products')]
    [MVCPath('/products')]
    [MVCHTTPMethod([httpGET])]
    function GetAllProducts: TObjectList<TProduct>;

    [MVCDoc('Returns a custom JSON object')]
    [MVCPath('/json/object')]
    [MVCHTTPMethod([httpGET])]
    function GetJSONObject: TJSONObject;

    [MVCDoc('Returns a custom JSON array')]
    [MVCPath('/json/array')]
    [MVCHTTPMethod([httpGET])]
    function GetJSONArray: TJSONArray;

    [MVCDoc('Returns data as a DataSet')]
    [MVCPath('/dataset')]
    [MVCHTTPMethod([httpGET])]
    function GetDataSet: TDataSet;

    [MVCDoc('Returns multiple objects in a dictionary')]
    [MVCPath('/dashboard')]
    [MVCHTTPMethod([httpGET])]
    function GetDashboard: IMVCObjectDictionary;

    [MVCDoc('Returns customers produced by an injected service')]
    [MVCPath('/di/customers')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomersFromService(
      [MVCInject] const CustomerService: ICustomerService
    ): TObjectList<TCustomer>;

    [MVCDoc('Returns customer with IMVCResponse wrapper')]
    [MVCPath('/responses/customer/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomerWithResponse(const id: Integer): IMVCResponse;

    [MVCDoc('Creates a new customer')]
    [MVCPath('/customers')]
    [MVCHTTPMethod([httpPOST])]
    [MVCConsumes(TMVCMediaType.APPLICATION_JSON)]
    function CreateCustomer(
      [MVCFromBody] const Customer: TCustomer
    ): IMVCResponse;

    [MVCPath('/health')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function GetHealth: IMVCResponse;

    [MVCPath('/banner/escaped')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function GetBannerEscaped: IMVCResponse;

    [MVCPath('/banner')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function GetBanner: String;

    [MVCPath('/health/details')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function GetHealthDetails: IMVCResponse;
  end;

implementation

uses
  System.SysUtils,
  System.IOUtils,
  System.DateUtils;

function TFunctionalActionsController.GetString: String;
begin
  Result := 'Hello from Functional Actions!';
end;

function TFunctionalActionsController.GetInteger: Integer;
begin
  Result := 4;
end;

function TFunctionalActionsController.GetBoolean: Boolean;
begin
  Result := True;
end;

function TFunctionalActionsController.GetFloat: Double;
begin
  Result := 3.14159265358979;
end;

function TFunctionalActionsController.GetServerInfo: TServerInfo;
begin
  Result.Version := '3.5.0-silicon';
  Result.Uptime := 3600;
  Result.ActiveConnections := 42;
  Result.ServerName := 'FunctionalActionsDemo';
end;

function TFunctionalActionsController.GetAPIStatus: TAPIStatus;
begin
  Result.Status := 'healthy';
  Result.Message := 'All systems operational';
  Result.Timestamp := Now;
  Result.RequestID := TGUID.NewGuid.ToString;
end;

function TFunctionalActionsController.GetCustomerSummaries: TArray<TCustomerSummary>;
begin
  SetLength(Result, 3);

  Result[0].ID := 1;
  Result[0].Name := 'Daniele Teti';
  Result[0].OrderCount := 15;
  Result[0].TotalSpent := 1250.00;

  Result[1].ID := 2;
  Result[1].Name := 'Peter Parker';
  Result[1].OrderCount := 8;
  Result[1].TotalSpent := 450.50;

  Result[2].ID := 3;
  Result[2].Name := 'Bruce Wayne';
  Result[2].OrderCount := 42;
  Result[2].TotalSpent := 999999.99;
end;

function TFunctionalActionsController.GetCategories: TArray<TProductCategory>;
begin
  SetLength(Result, 3);

  Result[0].ID := 1;
  Result[0].Name := 'Books';
  Result[0].ProductCount := 150;
  Result[0].Description := 'Technical books and guides';

  Result[1].ID := 2;
  Result[1].Name := 'Software';
  Result[1].ProductCount := 45;
  Result[1].Description := 'Development tools and IDEs';

  Result[2].ID := 3;
  Result[2].Name := 'Hardware';
  Result[2].ProductCount := 30;
  Result[2].Description := 'Servers and workstations';
end;

function TFunctionalActionsController.GetCustomer(const id: Integer): TCustomer;
begin
  if (id < 1) or (id > 4) then
    Exit(nil);

  Result := TCustomer.Create;
  Result.ID := id;
  case id of
    1: begin
      Result.Name := 'Daniele Teti';
      Result.Email := 'daniele@example.com';
      Result.City := 'Rome';
    end;
    2: begin
      Result.Name := 'Peter Parker';
      Result.Email := 'peter@dailybugle.com';
      Result.City := 'New York';
    end;
    3: begin
      Result.Name := 'Bruce Wayne';
      Result.Email := 'bruce@wayneenterprises.com';
      Result.City := 'Gotham';
    end;
    4: begin
      Result.Name := 'Tony Stark';
      Result.Email := 'tony@starkindustries.com';
      Result.City := 'New York';
    end;
  end;
  Result.Active := True;
end;

function TFunctionalActionsController.GetProduct(const id: Integer): TProduct;
begin
  if (id < 1) or (id > 3) then
    Exit(nil);

  Result := TProduct.Create;
  Result.ID := id;
  case id of
    1: begin
      Result.Name := 'DMVCFramework Book';
      Result.Description := 'The Official Guide - Second Edition';
      Result.Price := 49.99;
      Result.InStock := True;
    end;
    2: begin
      Result.Name := 'Delphi IDE License';
      Result.Description := 'Professional Edition';
      Result.Price := 1499.00;
      Result.InStock := True;
    end;
    3: begin
      Result.Name := 'Server Hardware';
      Result.Description := 'High-performance server';
      Result.Price := 2999.00;
      Result.InStock := False;
    end;
  end;
end;

function TFunctionalActionsController.GetAllCustomers: TObjectList<TCustomer>;
var
  lCustomer: TCustomer;
begin
  Result := TObjectList<TCustomer>.Create(True);

  lCustomer := TCustomer.Create;
  lCustomer.ID := 1;
  lCustomer.Name := 'Daniele Teti';
  lCustomer.Email := 'daniele@example.com';
  lCustomer.City := 'Rome';
  lCustomer.Active := True;
  Result.Add(lCustomer);

  lCustomer := TCustomer.Create;
  lCustomer.ID := 2;
  lCustomer.Name := 'Peter Parker';
  lCustomer.Email := 'peter@dailybugle.com';
  lCustomer.City := 'New York';
  lCustomer.Active := True;
  Result.Add(lCustomer);

  lCustomer := TCustomer.Create;
  lCustomer.ID := 3;
  lCustomer.Name := 'Bruce Wayne';
  lCustomer.Email := 'bruce@wayneenterprises.com';
  lCustomer.City := 'Gotham';
  lCustomer.Active := True;
  Result.Add(lCustomer);

  lCustomer := TCustomer.Create;
  lCustomer.ID := 4;
  lCustomer.Name := 'Tony Stark';
  lCustomer.Email := 'tony@starkindustries.com';
  lCustomer.City := 'New York';
  lCustomer.Active := True;
  Result.Add(lCustomer);
end;

function TFunctionalActionsController.GetAllProducts: TObjectList<TProduct>;
var
  lProduct: TProduct;
begin
  Result := TObjectList<TProduct>.Create(True);

  lProduct := TProduct.Create;
  lProduct.ID := 1;
  lProduct.Name := 'DMVCFramework Book';
  lProduct.Description := 'The Official Guide - Second Edition';
  lProduct.Price := 49.99;
  lProduct.InStock := True;
  Result.Add(lProduct);

  lProduct := TProduct.Create;
  lProduct.ID := 2;
  lProduct.Name := 'Delphi IDE License';
  lProduct.Description := 'Professional Edition';
  lProduct.Price := 1499.00;
  lProduct.InStock := True;
  Result.Add(lProduct);

  lProduct := TProduct.Create;
  lProduct.ID := 3;
  lProduct.Name := 'Server Hardware';
  lProduct.Description := 'High-performance server';
  lProduct.Price := 2999.00;
  lProduct.InStock := False;
  Result.Add(lProduct);
end;

function TFunctionalActionsController.GetJSONObject: TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.AddPair('framework', 'DMVCFramework');
  Result.AddPair('version', '3.5.0-silicon');
  Result.AddPair('author', 'Daniele Teti');
  Result.AddPair('features', TJSONArray.Create
    .Add('Functional Actions')
    .Add('Dependency Injection')
    .Add('Active Record')
    .Add('Swagger Support')
  );
end;

function TFunctionalActionsController.GetJSONArray: TJSONArray;
begin
  Result := TJSONArray.Create;
  Result.Add(TJSONObject.Create
    .AddPair('id', TJSONNumber.Create(1))
    .AddPair('name', 'First Item')
  );
  Result.Add(TJSONObject.Create
    .AddPair('id', TJSONNumber.Create(2))
    .AddPair('name', 'Second Item')
  );
  Result.Add(TJSONObject.Create
    .AddPair('id', TJSONNumber.Create(3))
    .AddPair('name', 'Third Item')
  );
end;

function TFunctionalActionsController.GetDataSet: TDataSet;
var
  lMemTable: TFDMemTable;
begin
  lMemTable := TFDMemTable.Create(nil);
  lMemTable.FieldDefs.Add('ID', ftInteger);
  lMemTable.FieldDefs.Add('Name', ftString, 100);
  lMemTable.FieldDefs.Add('Email', ftString, 100);
  lMemTable.CreateDataSet;

  lMemTable.AppendRecord([1, 'Daniele Teti', 'daniele@example.com']);
  lMemTable.AppendRecord([2, 'Peter Parker', 'peter@dailybugle.com']);
  lMemTable.AppendRecord([3, 'Bruce Wayne', 'bruce@wayneenterprises.com']);

  Result := lMemTable;
end;

function TFunctionalActionsController.GetDashboard: IMVCObjectDictionary;
begin
  Result := ObjectDict()
    .Add('customers', GetAllCustomers)
    .Add('products', GetAllProducts);
end;

function TFunctionalActionsController.GetCustomersFromService(
  const CustomerService: ICustomerService): TObjectList<TCustomer>;
begin
  Result := CustomerService.GetAll;
end;

function TFunctionalActionsController.GetCustomerWithResponse(
  const id: Integer): IMVCResponse;
var
  lCustomer: TCustomer;
begin
  lCustomer := GetCustomer(id);
  if Assigned(lCustomer) then
    Result := OKResponse(lCustomer)
  else
    Result := NotFoundResponse('Customer not found');
end;

function TFunctionalActionsController.CreateCustomer(
  const Customer: TCustomer): IMVCResponse;
begin
  if Customer.Name.IsEmpty then
    Exit(BadRequestResponse('Name is required'));

  if Customer.Email.IsEmpty then
    Exit(BadRequestResponse('Email is required'));

  Customer.ID := Random(1000) + 100;

  Result := CreatedResponse('/api/customers/' + Customer.ID.ToString,
    Customer);
end;

function TFunctionalActionsController.GetHealth: IMVCResponse;
begin
  if TFile.Exists(TPath.Combine(AppPath, 'maintenance.flag')) then
    Result := StatusResponse(HTTP_STATUS.ServiceUnavailable,
      'DRAINING: maintenance in progress')
  else
    Result := OKResponse('OK');
end;

function TFunctionalActionsController.GetBannerEscaped: IMVCResponse;
begin
  Result := OKResponse('<b>Library closed on Monday</b>');
end;

function TFunctionalActionsController.GetBanner: String;
begin
  Result := '<b>Library closed on Monday</b>';
end;

function TFunctionalActionsController.GetHealthDetails: IMVCResponse;
begin
  Result := OKResponse(TCustomer.Create(1, 'Daniele Teti',
    'daniele@example.com', 'Rome'));
end;

end.
