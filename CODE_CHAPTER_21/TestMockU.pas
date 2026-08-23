// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit TestMockU;

interface

uses
  DUnitX.TestFramework,
  System.Generics.Collections,
  EntitiesU,
  ServicesU;

type
  // A mock that implements the SAME interface as the real
  // service, but returns fixed, predictable data and never
  // touches a database or network.
  TMockCustomerService = class(TInterfacedObject, ICustomerService)
  protected
    function GetAll: TObjectList<TCustomer>;
    function GetByID(const ID: Integer): TCustomer;
  end;

  [TestFixture]
  TInjectionTests = class
  public
    [Test]
    procedure MockServiceIsResolvedInsteadOfTheRealOne;
    [Test]
    procedure SingletonClockKeepsTheSameStartTime;
    [Test]
    procedure TransientCustomerServiceGivesFreshInstances;
  end;

implementation

uses
  MVCFramework.Container;

{ TMockCustomerService }

function TMockCustomerService.GetAll: TObjectList<TCustomer>;
begin
  Result := TObjectList<TCustomer>.Create(True);
  Result.Add(TCustomer.Create(99, 'Steve Rogers', 'Brooklyn'));
end;

function TMockCustomerService.GetByID(
  const ID: Integer): TCustomer;
begin
  Result := TCustomer.Create(ID, 'Steve Rogers', 'Brooklyn');
end;

{ TInjectionTests }

procedure TInjectionTests.MockServiceIsResolvedInsteadOfTheRealOne;
begin
  // Build a throwaway container that registers the MOCK against
  // ICustomerService. No real service, no server, no database.
  var lContainer := NewMVCServiceContainer;
  lContainer.RegisterType(TMockCustomerService, ICustomerService,
    TRegistrationType.Transient);
  lContainer.Build;

  var lResolver := NewServiceContainerResolver(lContainer);
  var lService := lResolver.Resolve(TypeInfo(ICustomerService))
    as ICustomerService;

  var lCustomers := lService.GetAll;
  try
    Assert.AreEqual(1, lCustomers.Count);
    Assert.AreEqual('Steve Rogers', lCustomers[0].Name);
    Assert.AreEqual(99, lCustomers[0].ID);
  finally
    lCustomers.Free;
  end;
end;

procedure TInjectionTests.SingletonClockKeepsTheSameStartTime;
begin
  var lContainer := NewMVCServiceContainer;
  lContainer.RegisterType(TClockService, IClockService,
    TRegistrationType.Singleton);
  lContainer.Build;

  // Two separate "requests" must see the SAME instance.
  var lResolver1 := NewServiceContainerResolver(lContainer);
  var lClock1 := lResolver1.Resolve(TypeInfo(IClockService))
    as IClockService;

  var lResolver2 := NewServiceContainerResolver(lContainer);
  var lClock2 := lResolver2.Resolve(TypeInfo(IClockService))
    as IClockService;

  Assert.AreEqual(lClock1.StartedAt, lClock2.StartedAt,
    'Singleton must keep the same StartedAt');
end;

procedure TInjectionTests.TransientCustomerServiceGivesFreshInstances;
begin
  var lContainer := NewMVCServiceContainer;
  lContainer.RegisterType(TCustomerService, ICustomerService,
    TRegistrationType.Transient);
  lContainer.Build;

  var lResolver := NewServiceContainerResolver(lContainer);
  var lA := lResolver.Resolve(TypeInfo(ICustomerService));
  var lB := lResolver.Resolve(TypeInfo(ICustomerService));

  Assert.AreNotEqual(lA, lB,
    'Transient must return a fresh instance each time');
end;

initialization

TDUnitX.RegisterTestFixture(TInjectionTests);

end.
