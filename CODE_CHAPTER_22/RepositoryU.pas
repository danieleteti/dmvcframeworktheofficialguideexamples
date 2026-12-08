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

function TProductRepository.FindAffordable(
  const MaxPrice: Currency): TObjectList<TProduct>;
begin
  Result := GetWhere('price <= ? ORDER BY price',
    [MaxPrice], [ftCurrency]);
end;

end.
