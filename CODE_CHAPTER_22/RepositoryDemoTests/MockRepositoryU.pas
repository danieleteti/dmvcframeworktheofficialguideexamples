// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit MockRepositoryU;

// An in-memory IMVCRepository<TProduct> for unit tests. No
// database, no connection: the controller cannot tell the
// difference, because it only ever sees the interface.

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Data.DB,
  MVCFramework.Repository,
  EntitiesU;

type
  TMockProductRepository = class(TInterfacedObject,
    IMVCRepository<TProduct>)
  private
    fStore: TObjectList<TProduct>;
    fNextID: Int64;
    function Clone(const Src: TProduct): TProduct;
  public
    constructor Create;
    destructor Destroy; override;

    // The handful of methods the controller actually calls.
    function GetAll: TObjectList<TProduct>;
    function GetByPK(const aValue: Int64;
      const RaiseExceptionIfNotFound: Boolean = True): TProduct;
      overload;
    procedure Insert(const aEntity: TProduct);
    procedure Update(const aEntity: TProduct;
      const RaiseExceptionIfNotFound: Boolean = True);
    procedure Delete(const aEntity: TProduct;
      const RaiseExceptionIfNotFound: Boolean = True);

    // The rest of the interface. A mock only needs to implement
    // what the test exercises; everything else stays a stub.
    function GetByPK(const aValue: string;
      const RaiseExceptionIfNotFound: Boolean = True): TProduct;
      overload;
    function GetByPK(const aValue: TGuid;
      const RaiseExceptionIfNotFound: Boolean = True): TProduct;
      overload;
    // Composite primary keys: TProduct has a single key column, so the
    // mock routes the one-element case to GetByPK and refuses the rest.
    function GetByPKs(const aValues: array of const;
      const RaiseExceptionIfNotFound: Boolean = True): TProduct;
    procedure Store(const aEntity: TProduct);
    function GetWhere(const SQLWhere: string;
      const Params: array of Variant): TObjectList<TProduct>;
      overload;
    function GetWhere(const SQLWhere: string;
      const Params: array of Variant;
      const ParamTypes: array of TFieldType)
      : TObjectList<TProduct>; overload;
    function GetOneByWhere(const SQLWhere: string;
      const Params: array of Variant;
      const RaiseExceptionIfNotFound: Boolean = True): TProduct;
    function GetFirstByWhere(const SQLWhere: string;
      const Params: array of Variant;
      const RaiseExceptionIfNotFound: Boolean = True): TProduct;
    function SelectRQL(const RQL: string;
      const MaxRecordCount: Integer = 1000)
      : TObjectList<TProduct>;
    function GetOneByRQL(const RQL: string;
      const RaiseExceptionIfNotFound: Boolean = True): TProduct;
    function CountRQL(const RQL: string = ''): Int64;
    function DeleteRQL(const RQL: string = ''): Int64;
    function Select(const SQL: string;
      const Params: array of Variant): TObjectList<TProduct>;
      overload;
    function Select(const SQL: string;
      const Params: array of Variant;
      const ParamTypes: array of TFieldType)
      : TObjectList<TProduct>; overload;
    function SelectOne(const SQL: string;
      const Params: array of Variant;
      const RaiseExceptionIfNotFound: Boolean = True): TProduct;
    function SelectByNamedQuery(const QueryName: String;
      const Params: array of Variant;
      const ParamTypes: array of TFieldType)
      : TObjectList<TProduct>;
    function SelectRQLByNamedQuery(const QueryName: String;
      const Params: array of const;
      const MaxRecordCount: Integer = 1000)
      : TObjectList<TProduct>;
    function CountRQLByNamedQuery(const QueryName: string;
      const Params: array of const): Int64;
    function DeleteRQLByNamedQuery(const QueryName: String;
      const Params: array of const): Int64;
    function Count(const RQL: string = ''): Int64;
    function DeleteAll: Int64;
    function Exists(const aValue: Int64): Boolean; overload;
    function Exists(const aValue: string): Boolean; overload;
    function Exists(const aValue: TGuid): Boolean; overload;
    function Exists(const aValues: array of const): Boolean; overload;
  end;

implementation

{ TMockProductRepository }

constructor TMockProductRepository.Create;
begin
  inherited Create;
  fStore := TObjectList<TProduct>.Create(True);
  fNextID := 1;
end;

destructor TMockProductRepository.Destroy;
begin
  fStore.Free;
  inherited;
end;

function TMockProductRepository.Clone(
  const Src: TProduct): TProduct;
begin
  Result := TProduct.Create;
  Result.ID := Src.ID;
  Result.Description := Src.Description;
  Result.Price := Src.Price;
  Result.Stock := Src.Stock;
end;

function TMockProductRepository.GetAll: TObjectList<TProduct>;
var
  lProduct: TProduct;
begin
  Result := TObjectList<TProduct>.Create(True);
  for lProduct in fStore do
    Result.Add(Clone(lProduct));
end;

function TMockProductRepository.GetByPK(const aValue: Int64;
  const RaiseExceptionIfNotFound: Boolean): TProduct;
var
  lProduct: TProduct;
begin
  for lProduct in fStore do
    if lProduct.ID.ValueOrDefault = aValue then
      Exit(Clone(lProduct));
  if RaiseExceptionIfNotFound then
    raise Exception.CreateFmt('Product %d not found', [aValue]);
  Result := nil;
end;

procedure TMockProductRepository.Insert(const aEntity: TProduct);
begin
  aEntity.ID := fNextID;
  Inc(fNextID);
  fStore.Add(Clone(aEntity));
end;

procedure TMockProductRepository.Update(const aEntity: TProduct;
  const RaiseExceptionIfNotFound: Boolean);
var
  I: Integer;
begin
  for I := 0 to fStore.Count - 1 do
    if fStore[I].ID.ValueOrDefault = aEntity.ID.ValueOrDefault then
    begin
      fStore[I] := Clone(aEntity);
      Exit;
    end;
  if RaiseExceptionIfNotFound then
    raise Exception.Create('Product not found');
end;

procedure TMockProductRepository.Delete(const aEntity: TProduct;
  const RaiseExceptionIfNotFound: Boolean);
var
  I: Integer;
begin
  for I := 0 to fStore.Count - 1 do
    if fStore[I].ID.ValueOrDefault = aEntity.ID.ValueOrDefault then
    begin
      fStore.Delete(I);
      Exit;
    end;
  if RaiseExceptionIfNotFound then
    raise Exception.Create('Product not found');
end;

{ --- stubs: not exercised by the tests in this chapter -------------- }

function TMockProductRepository.GetByPK(const aValue: string;
  const RaiseExceptionIfNotFound: Boolean): TProduct;
begin
  raise ENotImplemented.Create('GetByPK(string)');
end;

function TMockProductRepository.GetByPK(const aValue: TGuid;
  const RaiseExceptionIfNotFound: Boolean): TProduct;
begin
  raise ENotImplemented.Create('GetByPK(TGuid)');
end;

function TMockProductRepository.GetByPKs(const aValues: array of const;
  const RaiseExceptionIfNotFound: Boolean): TProduct;
begin
  if Length(aValues) <> 1 then
    raise ENotImplemented.Create(
      'TProduct has a single primary key column');
  case aValues[0].VType of
    vtInteger:
      Result := GetByPK(aValues[0].VInteger, RaiseExceptionIfNotFound);
    vtInt64:
      Result := GetByPK(aValues[0].VInt64^, RaiseExceptionIfNotFound);
  else
    raise ENotImplemented.Create('GetByPKs(non-integer key)');
  end;
end;

procedure TMockProductRepository.Store(const aEntity: TProduct);
begin
  raise ENotImplemented.Create('Store');
end;

function TMockProductRepository.GetWhere(const SQLWhere: string;
  const Params: array of Variant): TObjectList<TProduct>;
begin
  raise ENotImplemented.Create('GetWhere');
end;

function TMockProductRepository.GetWhere(const SQLWhere: string;
  const Params: array of Variant;
  const ParamTypes: array of TFieldType): TObjectList<TProduct>;
begin
  raise ENotImplemented.Create('GetWhere');
end;

function TMockProductRepository.GetOneByWhere(
  const SQLWhere: string; const Params: array of Variant;
  const RaiseExceptionIfNotFound: Boolean): TProduct;
begin
  raise ENotImplemented.Create('GetOneByWhere');
end;

function TMockProductRepository.GetFirstByWhere(
  const SQLWhere: string; const Params: array of Variant;
  const RaiseExceptionIfNotFound: Boolean): TProduct;
begin
  raise ENotImplemented.Create('GetFirstByWhere');
end;

function TMockProductRepository.SelectRQL(const RQL: string;
  const MaxRecordCount: Integer): TObjectList<TProduct>;
begin
  raise ENotImplemented.Create('SelectRQL');
end;

function TMockProductRepository.GetOneByRQL(const RQL: string;
  const RaiseExceptionIfNotFound: Boolean): TProduct;
begin
  raise ENotImplemented.Create('GetOneByRQL');
end;

function TMockProductRepository.CountRQL(const RQL: string): Int64;
begin
  raise ENotImplemented.Create('CountRQL');
end;

function TMockProductRepository.DeleteRQL(const RQL: string): Int64;
begin
  raise ENotImplemented.Create('DeleteRQL');
end;

function TMockProductRepository.Select(const SQL: string;
  const Params: array of Variant): TObjectList<TProduct>;
begin
  raise ENotImplemented.Create('Select');
end;

function TMockProductRepository.Select(const SQL: string;
  const Params: array of Variant;
  const ParamTypes: array of TFieldType): TObjectList<TProduct>;
begin
  raise ENotImplemented.Create('Select');
end;

function TMockProductRepository.SelectOne(const SQL: string;
  const Params: array of Variant;
  const RaiseExceptionIfNotFound: Boolean): TProduct;
begin
  raise ENotImplemented.Create('SelectOne');
end;

function TMockProductRepository.SelectByNamedQuery(
  const QueryName: String; const Params: array of Variant;
  const ParamTypes: array of TFieldType): TObjectList<TProduct>;
begin
  raise ENotImplemented.Create('SelectByNamedQuery');
end;

function TMockProductRepository.SelectRQLByNamedQuery(
  const QueryName: String; const Params: array of const;
  const MaxRecordCount: Integer): TObjectList<TProduct>;
begin
  raise ENotImplemented.Create('SelectRQLByNamedQuery');
end;

function TMockProductRepository.CountRQLByNamedQuery(
  const QueryName: string; const Params: array of const): Int64;
begin
  raise ENotImplemented.Create('CountRQLByNamedQuery');
end;

function TMockProductRepository.DeleteRQLByNamedQuery(
  const QueryName: String; const Params: array of const): Int64;
begin
  raise ENotImplemented.Create('DeleteRQLByNamedQuery');
end;

function TMockProductRepository.Count(const RQL: string): Int64;
begin
  Result := fStore.Count;
end;

function TMockProductRepository.DeleteAll: Int64;
begin
  Result := fStore.Count;
  fStore.Clear;
end;

function TMockProductRepository.Exists(const aValue: Int64): Boolean;
var
  lProduct: TProduct;
begin
  for lProduct in fStore do
    if lProduct.ID.ValueOrDefault = aValue then
      Exit(True);
  Result := False;
end;

function TMockProductRepository.Exists(
  const aValue: string): Boolean;
begin
  raise ENotImplemented.Create('Exists(string)');
end;

function TMockProductRepository.Exists(
  const aValue: TGuid): Boolean;
begin
  raise ENotImplemented.Create('Exists(TGuid)');
end;

function TMockProductRepository.Exists(
  const aValues: array of const): Boolean;
begin
  Result := GetByPKs(aValues, False) <> nil;
end;

end.
