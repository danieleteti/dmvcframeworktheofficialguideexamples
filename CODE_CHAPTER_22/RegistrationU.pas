// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit RegistrationU;

interface

uses
  MVCFramework.Container;

procedure RegisterServices(AContainer: IMVCServiceContainer);

implementation

uses
  MVCFramework.Repository,
  RepositoryU,
  EntitiesU;

procedure RegisterServices(AContainer: IMVCServiceContainer);
begin
  AContainer.RegisterType(
    TMVCRepository<TProduct>,
    IMVCRepository<TProduct>,
    TRegistrationType.SingletonPerRequest);

  AContainer.RegisterType(
    TProductRepository,
    IProductRepository,
    TRegistrationType.SingletonPerRequest);
end;

end.
