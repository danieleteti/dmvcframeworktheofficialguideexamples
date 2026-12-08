// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit EntitiesU;

interface

uses
  MVCFramework.Serializer.Commons;

type
  [MVCNameCase(ncLowerCase)]
  THero = class
  private
    FID: Integer;
    FName: String;
    FAlias: String;
    FCity: String;
  public
    property ID: Integer read FID write FID;
    property Name: String read FName write FName;
    property Alias: String read FAlias write FAlias;
    property City: String read FCity write FCity;
    constructor Create(
      const AID: Integer;
      const AName, AAlias, ACity: String); overload;
    constructor Create; overload;
  end;

  [MVCNameCase(ncLowerCase)]
  TPatrol = class
  private
    FHeroID: Integer;
    FAlias: String;
    FCity: String;
    FStartsAt: TTime;
    FEndsAt: TTime;
  public
    constructor Create(const AHeroID: Integer; const AAlias, ACity: String;
      const AStartsAt, AEndsAt: TTime);
    property HeroID: Integer read FHeroID write FHeroID;
    property Alias: String read FAlias write FAlias;
    property City: String read FCity write FCity;
    property StartsAt: TTime read FStartsAt write FStartsAt;
    property EndsAt: TTime read FEndsAt write FEndsAt;
  end;

  [MVCNameCase(ncLowerCase)]
  TPatrolChange = class
  private
    FChangedAt: TDateTime;
    FDescription: String;
  public
    constructor Create(const AChangedAt: TDateTime; const ADescription: String);
    property ChangedAt: TDateTime read FChangedAt write FChangedAt;
    property Description: String read FDescription write FDescription;
  end;

  [MVCNameCase(ncLowerCase)]
  THeroSearch = class
  private
    FCities: TArray<String>;
    FAliasContains: String;
  public
    property Cities: TArray<String> read FCities write FCities;
    property AliasContains: String
      read FAliasContains write FAliasContains;
  end;

  [MVCNameCase(ncLowerCase)]
  TMission = class
  private
    FID: Integer;
    FHeroAlias: String;
    FTarget: String;
  public
    constructor Create(const AID: Integer;
      const AHeroAlias, ATarget: String); overload;
    constructor Create; overload;
    [MVCSerializeAsSqids]
    property ID: Integer read FID write FID;
    property HeroAlias: String read FHeroAlias write FHeroAlias;
    property Target: String read FTarget write FTarget;
  end;

implementation

constructor TMission.Create(const AID: Integer;
  const AHeroAlias, ATarget: String);
begin
  inherited Create;
  FID := AID;
  FHeroAlias := AHeroAlias;
  FTarget := ATarget;
end;

constructor TMission.Create;
begin
  inherited Create;
end;

constructor THero.Create(
  const AID: Integer;
  const AName, AAlias, ACity: String);
begin
  inherited Create;
  FID := AID;
  FName := AName;
  FAlias := AAlias;
  FCity := ACity;
end;

constructor THero.Create;
begin
  inherited Create;
end;

constructor TPatrol.Create(const AHeroID: Integer; const AAlias, ACity: String;
  const AStartsAt, AEndsAt: TTime);
begin
  inherited Create;
  FHeroID := AHeroID;
  FAlias := AAlias;
  FCity := ACity;
  FStartsAt := AStartsAt;
  FEndsAt := AEndsAt;
end;

constructor TPatrolChange.Create(const AChangedAt: TDateTime;
  const ADescription: String);
begin
  inherited Create;
  FChangedAt := AChangedAt;
  FDescription := ADescription;
end;

end.
