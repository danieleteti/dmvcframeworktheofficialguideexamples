// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.PeopleU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  EntitiesU;

type
  [MVCPath('/api/people')]
  TPeopleController = class(TMVCController)
  public
    // The framework deserializes the body into a TPerson and, because
    // TPerson carries validators, validates it BEFORE this action runs.
    // An invalid body never reaches the code below: the client gets a
    // 422 instead.
    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    function CreatePerson(
      [MVCFromBody] Person: TPerson): IMVCResponse;
  end;

implementation

uses
  System.SysUtils,
  MVCFramework.Logger;

function TPeopleController.CreatePerson(
  [MVCFromBody] Person: TPerson): IMVCResponse;
begin
  // We only get here when Person is valid.
  LogI('Accepted ' + Person.FirstName + ' ' + Person.LastName);
  Result := CreatedResponse('/api/people',
    'Person ' + Person.FirstName + ' ' + Person.LastName +
    ' created');
end;

end.
