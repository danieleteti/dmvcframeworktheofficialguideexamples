// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit ServicesU;

interface

uses
  EntitiesU,
  MVCFramework.Container,
  System.Generics.Collections;

type
  // A plain business service. It hands back a list of customers.
  // Registered as Transient: a fresh instance per resolution.
  ICustomerService = interface
    ['{6A0E6D3E-7C3B-4D2E-9A8C-1F5E2B7D9C40}']
    function GetAll: TObjectList<TCustomer>;
    function GetByID(const ID: Integer): TCustomer;
  end;

  TCustomerService = class(TInterfacedObject, ICustomerService)
  protected
    function GetAll: TObjectList<TCustomer>;
    function GetByID(const ID: Integer): TCustomer;
  end;

  // A service whose value must stay stable for the whole process.
  // Registered as Singleton: one instance shared by every request.
  IClockService = interface
    ['{3B1C9E5A-4D8F-41A2-8E6B-7C2A0F9D1E33}']
    function StartedAt: TDateTime;
    function Uptime: String;
  end;

  TClockService = class(TInterfacedObject, IClockService)
  private
    fStartedAt: TDateTime;
  public
    constructor Create;
    function StartedAt: TDateTime;
    function Uptime: String;
  end;

  // A service that needs construction logic (a configured prefix).
  // Registered with a factory delegate.
  IGreetingService = interface
    ['{0F7A2C1D-5E63-4B98-A1D4-9C8E3F2B6A77}']
    function Greet(const AName: String): String;
  end;

  TGreetingService = class(TInterfacedObject, IGreetingService)
  private
    fPrefix: String;
  public
    constructor Create(const APrefix: String);
    function Greet(const AName: String): String;
  end;

procedure RegisterServices(Container: IMVCServiceContainer);

implementation

uses
  System.SysUtils,
  System.DateUtils,
  MVCFramework.Commons;

procedure RegisterServices(Container: IMVCServiceContainer);
begin
  // Transient: a brand-new TCustomerService for each resolution.
  Container.RegisterType(TCustomerService, ICustomerService,
    TRegistrationType.Transient);

  // Singleton: a single TClockService for the whole process, so
  // StartedAt is identical across every request.
  Container.RegisterType(TClockService, IClockService,
    TRegistrationType.Singleton);

  // Factory registration: the container does not new the class
  // itself, it calls our delegate, which can read configuration
  // and pass constructor arguments.
  Container.RegisterType(
    function: TInterfacedObject
    begin
      Result := TGreetingService.Create(
        dotEnv.Env('greeting.prefix', 'Hello'));
    end,
    IGreetingService,
    TRegistrationType.Singleton);
end;

{ TCustomerService }

function TCustomerService.GetAll: TObjectList<TCustomer>;
begin
  Result := TObjectList<TCustomer>.Create(True);
  Result.AddRange([
    TCustomer.Create(1, 'Bruce Wayne', 'Gotham'),
    TCustomer.Create(2, 'Peter Parker', 'New York'),
    TCustomer.Create(3, 'Scott Lang', 'San Francisco'),
    TCustomer.Create(4, 'Tony Stark', 'Malibu')
  ]);
end;

function TCustomerService.GetByID(const ID: Integer): TCustomer;
begin
  var lList := GetAll;
  try
    for var lCustomer in lList do
    begin
      if lCustomer.ID = ID then
        Exit(lList.Extract(lCustomer));
    end;
    Result := nil;
  finally
    lList.Free;
  end;
end;

{ TClockService }

constructor TClockService.Create;
begin
  inherited Create;
  fStartedAt := Now;
end;

function TClockService.StartedAt: TDateTime;
begin
  Result := fStartedAt;
end;

function TClockService.Uptime: String;
begin
  Result := Format('%d seconds',
    [SecondsBetween(Now, fStartedAt)]);
end;

{ TGreetingService }

constructor TGreetingService.Create(const APrefix: String);
begin
  inherited Create;
  fPrefix := APrefix;
end;

function TGreetingService.Greet(const AName: String): String;
begin
  Result := fPrefix + ', ' + AName + '!';
end;

end.
