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
  IHeroesService = interface
    ['{6E2B1F0A-2C9D-4D7E-9C2A-1B3D5E7F8A90}']
    function GetAll: TObjectList<THero>;
    function GetByID(const ID: Integer): THero;
  end;

  THeroesService = class(TInterfacedObject, IHeroesService)
  protected
    function GetAll: TObjectList<THero>;
    function GetByID(const ID: Integer): THero;
  end;

procedure RegisterServices(Container: IMVCServiceContainer);

function Teams: TList<String>;

implementation

uses
  System.SysUtils;

var
  gTeams: TList<String>;

function Teams: TList<String>;
begin
  Result := gTeams;
end;

procedure RegisterServices(Container: IMVCServiceContainer);
begin
  Container.RegisterType(THeroesService, IHeroesService,
    TRegistrationType.SingletonPerRequest);
end;

function THeroesService.GetAll: TObjectList<THero>;
begin
  Result := TObjectList<THero>.Create(True);
  Result.AddRange([
    THero.Create(1, 'Hulk', 'Bruce Banner', 'Avengers', True, 'founder',
      'Strongest there is.'#10'Do not make him angry <seriously>.'),
    THero.Create(2, 'Spider-Man', 'Peter Parker', 'Avengers', True),
    THero.Create(3, 'Ant-Man', 'Scott Lang', 'Avengers', False, 'reserve'),
    THero.Create(4, 'Iron Man', 'Tony Stark', 'Avengers', True, 'founder',
      'Suit Mark 85.'#10'Funds the team.'),
    THero.Create(5, 'Captain America', 'Steve Rogers',
      'Avengers', False, 'reserve'),
    THero.Create(6, 'Black Widow', 'Natasha Romanoff',
      'Avengers', True, 'founder'),
    THero.Create(7, 'Scarlet Witch', 'Wanda Maximoff',
      'Avengers', True)
  ]);
end;

function THeroesService.GetByID(const ID: Integer): THero;
var
  lAll: TObjectList<THero>;
  lHero: THero;
begin
  Result := nil;
  lAll := GetAll;
  try
    for lHero in lAll do
    begin
      if lHero.ID = ID then
      begin
        Result := THero.Create(lHero.ID, lHero.Alias, lHero.RealName,
          lHero.Team, lHero.Active, lHero.Rank, lHero.Notes);
        Break;
      end;
    end;
  finally
    lAll.Free;
  end;
end;

initialization

gTeams := TList<String>.Create;
gTeams.AddRange(['Avengers', 'Defenders', 'Fantastic Four']);

finalization

gTeams.Free;

end.
