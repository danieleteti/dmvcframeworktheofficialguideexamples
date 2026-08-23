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

procedure RegisterServices(Container: IMVCServiceContainer);

implementation

uses
  MVCFramework.Repository,
  RepositoryU,
  EntitiesU;

procedure RegisterServices(Container: IMVCServiceContainer);
begin
  // The base, generic repository for TProduct. One registration
  // gives every controller a ready-to-inject IMVCRepository<TProduct>.
  Container.RegisterType(
    TMVCRepository<TProduct>,
    IMVCRepository<TProduct>,
    TRegistrationType.SingletonPerRequest);

  // The custom repository, registered behind its own interface.
  Container.RegisterType(
    TProductRepository,
    IProductRepository,
    TRegistrationType.SingletonPerRequest);
end;

end.
