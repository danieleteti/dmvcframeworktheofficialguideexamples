unit ServicesU;

interface

uses
  System.Generics.Collections,
  MVCFramework.Container,
  EntitiesU;

type
  /// <summary>
  /// A small service that produces Customer data. In a real
  /// application this would talk to a database or an external
  /// API. Here it returns in-memory sample data so we can focus
  /// on how a Functional Action consumes an injected service.
  /// </summary>
  ICustomerService = interface
    ['{0E2B0D8E-3C7A-4C5E-9B0A-6F8D2E1A7B44}']
    function GetAll: TObjectList<TCustomer>;
    function GetByID(const AID: Integer): TCustomer;
  end;

  TCustomerService = class(TInterfacedObject, ICustomerService)
  protected
    function GetAll: TObjectList<TCustomer>;
    function GetByID(const AID: Integer): TCustomer;
  end;

procedure RegisterServices(Container: IMVCServiceContainer);

implementation

uses
  System.SysUtils;

procedure RegisterServices(Container: IMVCServiceContainer);
begin
  Container.RegisterType(TCustomerService, ICustomerService,
    TRegistrationType.SingletonPerRequest);
end;

{ TCustomerService }

function TCustomerService.GetAll: TObjectList<TCustomer>;
begin
  Result := TObjectList<TCustomer>.Create(True);
  Result.Add(TCustomer.Create(1, 'Daniele Teti',
    'daniele@example.com', 'Rome'));
  Result.Add(TCustomer.Create(2, 'Bruce Wayne',
    'bruce@wayneenterprises.com', 'Gotham'));
  Result.Add(TCustomer.Create(3, 'Peter Parker',
    'peter@dailybugle.com', 'New York'));
end;

function TCustomerService.GetByID(const AID: Integer): TCustomer;
begin
  case AID of
    1: Result := TCustomer.Create(1, 'Daniele Teti',
         'daniele@example.com', 'Rome');
    2: Result := TCustomer.Create(2, 'Bruce Wayne',
         'bruce@wayneenterprises.com', 'Gotham');
    3: Result := TCustomer.Create(3, 'Peter Parker',
         'peter@dailybugle.com', 'New York');
  else
    Result := nil;
  end;
end;

end.
