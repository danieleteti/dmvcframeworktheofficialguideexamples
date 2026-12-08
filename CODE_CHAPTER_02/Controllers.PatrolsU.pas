// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.PatrolsU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  System.Generics.Collections,
  EntitiesU;

type
  [MVCPath('/api/patrols')]
  TPatrolsController = class(TMVCController)
  public
    [MVCPath('/($HeroID:int)')]
    [MVCHTTPMethod([httpGET])]
    function GetHeroPatrols(
      const HeroID: Integer): TObjectList<TPatrol>;

    [MVCPath('/($Day:date)')]
    [MVCHTTPMethod([httpGET])]
    function GetPatrolsOn(const Day: TDate): TObjectList<TPatrol>;

    [MVCPath('/($Day:date)/($At:time)')]
    [MVCHTTPMethod([httpGET])]
    function GetOnDuty(const Day: TDate;
      const At: TTime): TObjectList<TPatrol>;

    [MVCPath('/changes/($Since:datetime)')]
    [MVCHTTPMethod([httpGET])]
    function GetChangesSince(
      const Since: TDateTime): TObjectList<TPatrolChange>;
  end;

implementation

uses
  System.SysUtils,
  System.DateUtils,
  MVCFramework.Logger;

function Shifts: TObjectList<TPatrol>;
begin
  Result := TObjectList<TPatrol>.Create(True);
  Result.AddRange([
    TPatrol.Create(1, 'Batman', 'Gotham',
      EncodeTime(20, 0, 0, 0), EncodeTime(23, 59, 0, 0)),
    TPatrol.Create(2, 'Spider-Man', 'New York',
      EncodeTime(8, 0, 0, 0), EncodeTime(16, 0, 0, 0)),
    TPatrol.Create(3, 'Ant-Man', 'San Francisco',
      EncodeTime(12, 0, 0, 0), EncodeTime(20, 0, 0, 0)),
    TPatrol.Create(4, 'Iron Man', 'New York',
      EncodeTime(16, 0, 0, 0), EncodeTime(23, 59, 0, 0))
  ]);
end;

function CopyOf(const APatrol: TPatrol): TPatrol;
begin
  Result := TPatrol.Create(APatrol.HeroID, APatrol.Alias,
    APatrol.City, APatrol.StartsAt, APatrol.EndsAt);
end;

function PatrolsOn(const ADay: TDate): TObjectList<TPatrol>;
var
  lAll: TObjectList<TPatrol>;
  lPatrol: TPatrol;
begin
  Result := TObjectList<TPatrol>.Create(True);
  lAll := Shifts;
  try
    for lPatrol in lAll do
      if (DayOfTheWeek(ADay) <> DaySunday) or (lPatrol.HeroID = 1) then
        Result.Add(CopyOf(lPatrol));
  finally
    lAll.Free;
  end;
end;

function TPatrolsController.GetHeroPatrols(
  const HeroID: Integer): TObjectList<TPatrol>;
var
  I: Integer;
begin
  Result := Shifts;
  for I := Result.Count - 1 downto 0 do
    if Result[I].HeroID <> HeroID then
      Result.Delete(I);
end;

function TPatrolsController.GetPatrolsOn(
  const Day: TDate): TObjectList<TPatrol>;
begin
  Result := PatrolsOn(Day);
end;

function TPatrolsController.GetOnDuty(const Day: TDate;
  const At: TTime): TObjectList<TPatrol>;
var
  I: Integer;
begin
  Result := PatrolsOn(Day);
  for I := Result.Count - 1 downto 0 do
    if (At < Result[I].StartsAt) or (At >= Result[I].EndsAt) then
      Result.Delete(I);
end;

function TPatrolsController.GetChangesSince(
  const Since: TDateTime): TObjectList<TPatrolChange>;
var
  lChange: TPatrolChange;
begin
  LogI('Changes since ' + DateTimeToStr(Since) + ' (server local time)');
  Result := TObjectList<TPatrolChange>.Create(True);
  Result.AddRange([
    TPatrolChange.Create(EncodeDateTime(2026, 10, 20, 9, 0, 0, 0),
      'Spider-Man moved to the morning shift'),
    TPatrolChange.Create(EncodeDateTime(2026, 10, 22, 18, 30, 0, 0),
      'Iron Man took the evening shift in New York'),
    TPatrolChange.Create(EncodeDateTime(2026, 10, 24, 10, 15, 0, 0),
      'Ant-Man joined the San Francisco patrols')
  ]);
  for lChange in Result.ToArray do
    if lChange.ChangedAt <= Since then
      Result.Remove(lChange);
end;

end.
