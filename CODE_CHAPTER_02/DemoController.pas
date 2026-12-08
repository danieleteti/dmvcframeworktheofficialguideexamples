// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit DemoController;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  System.Generics.Collections,
  EntitiesU;

type
  [MVCPath('/api/heroes')]
  THeroesController = class(TMVCController)
  public
    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetHero(const ID: Integer): IMVCResponse;

    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetHeroes(
      [MVCFromQueryString('city', '')] const City: String
    ): TObjectList<THero>;

    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    function CreateHero(
      [MVCFromBody] const Hero: THero
    ): IMVCResponse;

    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpDELETE])]
    function DeleteHero(const ID: Integer): IMVCResponse;

    [MVCPath('/whoami')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function WhoAmI(
      [MVCFromHeader('User-Agent', 'unknown')]
        const UserAgent: String
    ): String;

    [MVCPath('/preferences')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function GetPreferences(
      [MVCFromCookie('theme', 'light')] const Theme: String
    ): String;
  end;

  [MVCPath('/api/searches')]
  THeroSearchesController = class(TMVCController)
  public
    [MVCPath('/heroes')]
    [MVCHTTPMethod([httpQUERY])]
    [MVCConsumes(TMVCMediaType.APPLICATION_JSON)]
    function SearchHeroes(
      [MVCFromBody] const Criteria: THeroSearch
    ): TObjectList<THero>;
  end;

  [MVCPath('/api/missions')]
  TMissionsController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetMissions: TObjectList<TMission>;

    [MVCPath('/($ID:sqids)')]
    [MVCHTTPMethod([httpGET])]
    function GetMission(const ID: Integer): IMVCResponse;

    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    function CreateMission(
      [MVCFromBody] const Mission: TMission
    ): IMVCResponse;
  end;

implementation

uses
  System.SysUtils,
  MVCFramework.Logger;

function SampleHeroes: TObjectList<THero>;
begin
  Result := TObjectList<THero>.Create(True);
  Result.AddRange([
    THero.Create(1, 'Bruce', 'Batman', 'Gotham'),
    THero.Create(2, 'Peter', 'Spider-Man', 'New York'),
    THero.Create(3, 'Scott', 'Ant-Man', 'San Francisco'),
    THero.Create(4, 'Tony', 'Iron Man', 'New York')
  ]);
end;

function THeroesController.GetHero(const ID: Integer): IMVCResponse;
var
  lHeroes: TObjectList<THero>;
  lHero: THero;
begin
  lHeroes := SampleHeroes;
  try
    for lHero in lHeroes do
      if lHero.ID = ID then
        Exit(OkResponse(lHeroes.Extract(lHero)));
    Result := NotFoundResponse(
      'No hero with ID ' + ID.ToString);
  finally
    lHeroes.Free;
  end;
end;

function THeroesController.GetHeroes(
  const City: String): TObjectList<THero>;
var
  lAll: TObjectList<THero>;
  lHero: THero;
begin
  Result := TObjectList<THero>.Create(True);
  lAll := SampleHeroes;
  try
    for lHero in lAll do
      if City.IsEmpty or SameText(lHero.City, City) then
        Result.Add(
          THero.Create(
            lHero.ID, lHero.Name, lHero.Alias, lHero.City));
  finally
    lAll.Free;
  end;
end;

function THeroesController.CreateHero(
  const Hero: THero): IMVCResponse;
begin
  Hero.ID := 100 + Random(900);
  LogI('Created hero ' + Hero.Alias);
  Result := CreatedResponse(
    '/api/heroes/' + Hero.ID.ToString, Hero);
end;

function THeroesController.DeleteHero(
  const ID: Integer): IMVCResponse;
begin
  if (ID < 1) or (ID > 4) then
    Exit(NotFoundResponse(
      'No hero with ID ' + ID.ToString));
  LogI('Deleted hero with ID ' + ID.ToString);
  Result := NoContentResponse;
end;

function THeroesController.WhoAmI(
  const UserAgent: String): String;
begin
  Result := 'Your client is: ' + UserAgent;
end;

function THeroesController.GetPreferences(
  const Theme: String): String;
begin
  Result := 'Selected theme: ' + Theme;
end;

function THeroSearchesController.SearchHeroes(
  const Criteria: THeroSearch): TObjectList<THero>;
var
  lAll: TObjectList<THero>;
  lHero: THero;
  lCityOk: Boolean;
  lCity: String;
begin
  Result := TObjectList<THero>.Create(True);
  lAll := SampleHeroes;
  try
    for lHero in lAll do
    begin
      lCityOk := Length(Criteria.Cities) = 0;
      for lCity in Criteria.Cities do
        lCityOk := lCityOk or SameText(lHero.City, lCity);
      if lCityOk and lHero.Alias.ToLower.Contains(
        Criteria.AliasContains.ToLower) then
        Result.Add(THero.Create(
          lHero.ID, lHero.Name, lHero.Alias, lHero.City));
    end;
  finally
    lAll.Free;
  end;
end;

function TMissionsController.GetMissions: TObjectList<TMission>;
begin
  Result := TObjectList<TMission>.Create(True);
  Result.AddRange([
    TMission.Create(1, 'Batman', 'Arkham Asylum'),
    TMission.Create(2, 'Spider-Man', 'Oscorp Tower')
  ]);
end;

function TMissionsController.GetMission(const ID: Integer): IMVCResponse;
begin
  case ID of
    1: Result := OKResponse(TMission.Create(1, 'Batman', 'Arkham Asylum'));
    2: Result := OKResponse(TMission.Create(2, 'Spider-Man', 'Oscorp Tower'));
  else
    Result := NotFoundResponse('No such mission');
  end;
end;

function TMissionsController.CreateMission(
  const Mission: TMission): IMVCResponse;
begin
  Mission.ID := 3;
  Result := CreatedResponse(
    '/api/missions/' + TMVCSqids.IntToSqid(Mission.ID), Mission);
end;

end.
