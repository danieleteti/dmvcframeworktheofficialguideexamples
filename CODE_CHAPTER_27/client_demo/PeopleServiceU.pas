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

// The same API the rest of ClientDemo calls by hand, declared once as a Delphi
// interface. TRESTAdapter<T> builds an implementation at runtime through
// TVirtualInterface, so the calling code sees ordinary methods and never
// touches a URL, a verb or a JSON payload.

interface

uses
  System.Generics.Collections,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons,
  MVCFramework.RESTAdapter,
  SampleEntitiesU;

type
  // Headers declared on the interface apply to every method below it.
  [Headers('User-Agent', 'Ch27-RESTAdapter')]
  IPeopleService = interface(IInvokable)
    ['{2F5A9E51-3C64-4C58-9D6E-7B0A2E4E9C11}']

    // The URL is relative to the base URL given to Build.
    // MVCListOf is what tells the adapter which class to fill the list with:
    // TObjectList<T> erases T at runtime, so the attribute carries it.
    [RESTResource(httpGET, '/api/people')]
    [MVCListOf(TPerson)]
    function GetPeople: TObjectList<TPerson>;

    // {id} in the URL is matched by name to the [Param('id')] argument.
    [RESTResource(httpGET, '/api/people/{id}')]
    function GetPerson([Param('id')] const ID: Integer): TPerson;

    // [Body] serializes the argument as the request body. The default is
    // AOwnsObject = True, so the adapter frees what you pass it.
    // This endpoint answers with a Created envelope rather than the entity,
    // so the method returns the raw body as a string.
    [RESTResource(httpPOST, '/api/people')]
    function CreatePerson([Body] const Person: TPerson): string;
  end;

implementation

end.
