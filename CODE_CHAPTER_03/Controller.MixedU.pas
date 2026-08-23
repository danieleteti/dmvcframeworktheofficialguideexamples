unit Controller.MixedU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  System.Generics.Collections,
  System.Classes,
  EntitiesU,
  RecordsU;

type
  /// <summary>
  /// Demonstrates mixing Functional and Procedural actions in the same controller.
  /// Shows when each approach is appropriate.
  /// </summary>
  [MVCDoc('Demonstrates mixing Functional and Procedural approaches')]
  [MVCPath('/api/mixed')]
  TMixedApproachController = class(TMVCController)
  public
    { === FUNCTIONAL APPROACH (Preferred) === }

    [MVCDoc('Functional: Returns all customers')]
    [MVCPath('/functional/customers')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomersFunctional: TObjectList<TCustomer>;

    [MVCDoc('Functional: Returns customer by ID')]
    [MVCPath('/functional/customers/($id)')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomerByIDFunctional(const id: Integer): IMVCResponse;

    [MVCDoc('Functional: Returns server status')]
    [MVCPath('/functional/status')]
    [MVCHTTPMethod([httpGET])]
    function GetStatusFunctional: TAPIStatus;

    [MVCDoc('Functional: Returns a file as stream')]
    [MVCPath('/functional/download')]
    [MVCHTTPMethod([httpGET])]
    function DownloadFileFunctional: TStream;

    { === PROCEDURAL APPROACH (When Needed) === }

    [MVCDoc('Procedural: SSE event stream')]
    [MVCPath('/procedural/events')]
    [MVCHTTPMethod([httpGET])]
    procedure StreamEvents;

    [MVCDoc('Functional: Redirect using RedirectResponse')]
    [MVCPath('/functional/redirect')]
    [MVCHTTPMethod([httpGET])]
    function RedirectToStatus: IMVCResponse;

    [MVCDoc('Functional: Custom headers work with Functional Actions')]
    [MVCPath('/functional/custom-headers')]
    [MVCHTTPMethod([httpGET])]
    function GetWithCustomHeaders: IMVCResponse;

    { === REFACTORING EXAMPLES === }

    [MVCDoc('LEGACY: Old procedural style - DO NOT USE')]
    [MVCPath('/legacy/customers')]
    [MVCHTTPMethod([httpGET])]
    procedure GetCustomersLegacy;

    [MVCDoc('MODERN: Same logic with Functional Action')]
    [MVCPath('/modern/customers')]
    [MVCHTTPMethod([httpGET])]
    function GetCustomersModern: TObjectList<TCustomer>;
  end;

implementation

uses
  System.SysUtils,
  System.DateUtils;

{ TMixedApproachController }

{ === FUNCTIONAL APPROACH === }

function TMixedApproachController.GetCustomersFunctional: TObjectList<TCustomer>;
var
  lCustomer: TCustomer;
begin
  // Clean and simple - framework handles serialization and memory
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
end;

function TMixedApproachController.GetCustomerByIDFunctional(
  const id: Integer): IMVCResponse;
var
  lCustomer: TCustomer;
begin
  // IMVCResponse for conditional responses
  if (id >= 1) and (id <= 2) then
  begin
    lCustomer := TCustomer.Create;
    lCustomer.ID := id;
    if id = 1 then
    begin
      lCustomer.Name := 'Daniele Teti';
      lCustomer.Email := 'daniele@example.com';
      lCustomer.City := 'Rome';
    end
    else
    begin
      lCustomer.Name := 'Peter Parker';
      lCustomer.Email := 'peter@dailybugle.com';
      lCustomer.City := 'New York';
    end;
    lCustomer.Active := True;
    Result := OKResponse(lCustomer);
  end
  else
    Result := NotFoundResponse('Customer with ID ' + id.ToString + ' not found');
end;

function TMixedApproachController.GetStatusFunctional: TAPIStatus;
begin
  // Record return - no memory management needed
  Result.Status := 'healthy';
  Result.Message := 'Mixed approach controller operational';
  Result.Timestamp := Now;
  Result.RequestID := TGUID.NewGuid.ToString;
end;

function TMixedApproachController.DownloadFileFunctional: TStream;
begin
  // Even file downloads can be Functional Actions!
  // Just set ContentType before returning and return a TStream

  ContentType := 'text/csv';
  Context.Response.SetCustomHeader('Content-Disposition',
    'attachment; filename="customers.csv"');

  // Use TStringStream directly - cleaner approach
  Result := TStringStream.Create(
    'ID,Name,Email,City' + sLineBreak +
    '1,Daniele Teti,daniele@example.com,Rome' + sLineBreak +
    '2,Peter Parker,peter@dailybugle.com,New York' + sLineBreak +
    '3,Bruce Wayne,bruce@wayneenterprises.com,Gotham' + sLineBreak,
    TEncoding.UTF8);
  // Framework takes ownership and frees the stream after sending
end;

{ === PROCEDURAL APPROACH (When Needed) === }

procedure TMixedApproachController.StreamEvents;
begin
  // Server-Sent Events require streaming multiple events
  // and cannot use Functional Actions which return single values

  Context.Response.ContentType := 'text/event-stream';
  Context.Response.SetCustomHeader('Cache-Control', 'no-cache');
  Context.Response.SetCustomHeader('Connection', 'keep-alive');

  // In a real implementation, you would stream events here
  // This is a simplified example
  ResponseStream
    .Append('data: {"message": "Event 1"}')
    .AppendLine
    .AppendLine
    .Append('data: {"message": "Event 2"}')
    .AppendLine
    .AppendLine;

  RenderResponseStream;
end;

function TMixedApproachController.RedirectToStatus: IMVCResponse;
begin
  // Redirects work with Functional Actions too!
  Result := RedirectResponse('/api/mixed/functional/status');
end;

function TMixedApproachController.GetWithCustomHeaders: IMVCResponse;
begin
  // Custom headers work perfectly with Functional Actions!
  // Just set them before returning
  Context.Response.SetCustomHeader('X-Custom-Header', 'CustomValue');
  Context.Response.SetCustomHeader('X-Request-ID', TGUID.NewGuid.ToString);
  Context.Response.SetCustomHeader('X-RateLimit-Remaining', '99');

  Result := OKResponse('Response with custom headers');
end;

{ === REFACTORING EXAMPLES === }

procedure TMixedApproachController.GetCustomersLegacy;
var
  lCustomers: TObjectList<TCustomer>;
  lCustomer: TCustomer;
begin
  // LEGACY STYLE - More verbose, manual memory management
  // This works but is not recommended for new code

  lCustomers := TObjectList<TCustomer>.Create(True);
  try
    lCustomer := TCustomer.Create;
    lCustomer.ID := 1;
    lCustomer.Name := 'Daniele Teti';
    lCustomer.Email := 'daniele@example.com';
    lCustomer.City := 'Rome';
    lCustomer.Active := True;
    lCustomers.Add(lCustomer);

    lCustomer := TCustomer.Create;
    lCustomer.ID := 2;
    lCustomer.Name := 'Peter Parker';
    lCustomer.Email := 'peter@dailybugle.com';
    lCustomer.City := 'New York';
    lCustomer.Active := True;
    lCustomers.Add(lCustomer);

    // Must use generic Render<T> and False to prevent double-free
    Render<TCustomer>(lCustomers, False);
  finally
    lCustomers.Free;
  end;
end;

function TMixedApproachController.GetCustomersModern: TObjectList<TCustomer>;
var
  lCustomer: TCustomer;
begin
  // MODERN STYLE - Clean, framework handles memory
  // Same result as legacy, but cleaner code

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

  // No try-finally, no Render call, no ownership parameter
  // Framework takes care of everything
end;

end.
