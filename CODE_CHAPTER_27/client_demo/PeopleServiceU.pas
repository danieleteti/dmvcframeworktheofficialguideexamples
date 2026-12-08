// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit PeopleServiceU;

interface

uses
  System.Generics.Collections,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  MVCFramework.RESTAdapter,
  SampleEntitiesU;

type
  [Headers('User-Agent', 'Ch27-RESTAdapter')]
  IPeopleService = interface(IInvokable)
    ['{2F5A9E51-3C64-4C58-9D6E-7B0A2E4E9C11}']

    [RESTResource(httpGET, '/api/people')]
    [MVCListOf(TPerson)]
    function GetPeople: TObjectList<TPerson>;

    [RESTResource(httpGET, '/api/people/{id}')]
    function GetPerson([Param('id')] const ID: Integer): TPerson;

    [RESTResource(httpPOST, '/api/people')]
    function CreatePerson([Body] const Person: TPerson): string;
  end;

implementation

end.
