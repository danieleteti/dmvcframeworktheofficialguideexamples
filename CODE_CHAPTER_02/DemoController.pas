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
    // Typed route parameter: ($ID) is bound to Integer ID.
    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpGET])]
    function GetHero(const ID: Integer): IMVCResponse;

    // [MVCFromQueryString] binds ?city=... with a default value.
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    function GetHeroes(
      [MVCFromQueryString('city', '')] const City: String
    ): TObjectList<THero>;

    // [MVCFromBody] deserializes the JSON request body into THero.
    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    function CreateHero(
      [MVCFromBody] const Hero: THero
    ): IMVCResponse;

    // No body to return: 204 No Content.
    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpDELETE])]
    function DeleteHero(const ID: Integer): IMVCResponse;

    // [MVCFromHeader] reads a request header into a parameter.
    [MVCPath('/whoami')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function WhoAmI(
      [MVCFromHeader('User-Agent', 'unknown')]
        const UserAgent: String
    ): String;

    // [MVCFromCookie] reads a cookie into a parameter.
    [MVCPath('/preferences')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function GetPreferences(
      [MVCFromCookie('theme', 'light')] const Theme: String
    ): String;
  end;

implementation

uses
  System.SysUtils,
  MVCFramework.Logger;

{ THeroesController }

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
var
  lCreated: THero;
begin
  // In a real app this would persist and assign the real ID.
  // The [MVCFromBody] parameter is owned by the engine, so we
  // echo a fresh copy that CreatedResponse can own and free.
  Hero.ID := 100 + Random(900);
  LogI('Created hero ' + Hero.Alias);
  lCreated := THero.Create(
    Hero.ID, Hero.Name, Hero.Alias, Hero.City);
  Result := CreatedResponse(
    '/api/heroes/' + Hero.ID.ToString,
    lCreated);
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

end.
