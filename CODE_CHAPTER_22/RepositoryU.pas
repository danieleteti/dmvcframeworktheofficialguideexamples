// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit RepositoryU;

interface

uses
  System.Generics.Collections,
  MVCFramework.Repository,
  EntitiesU;

type
  // A domain-specific repository. It IS an IMVCRepository<TProduct>
  // (every CRUD/RQL/SQL method is inherited), plus it adds methods
  // that speak the language of the business.
  IProductRepository = interface(IMVCRepository<TProduct>)
    ['{8E5E0E6F-2E9A-4F3D-9B6C-2C9B7A1E4D55}']
    function FindAffordable(const MaxPrice: Currency)
      : TObjectList<TProduct>;
  end;

  TProductRepository = class(TMVCRepository<TProduct>,
    IProductRepository)
  public
    function FindAffordable(const MaxPrice: Currency)
      : TObjectList<TProduct>;
  end;

implementation

uses
  Data.DB;

{ TProductRepository }

function TProductRepository.FindAffordable(
  const MaxPrice: Currency): TObjectList<TProduct>;
begin
  // Reuse the inherited GetWhere; the WHERE clause and its
  // parameters live in one place, not scattered across actions.
  Result := GetWhere('price <= ? ORDER BY price',
    [MaxPrice], [ftCurrency]);
end;

end.
