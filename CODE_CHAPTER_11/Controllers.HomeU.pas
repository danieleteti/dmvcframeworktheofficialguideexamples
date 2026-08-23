// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.HomeU;

interface

uses
  MVCFramework,
  MVCFramework.Commons;

type
  [MVCPath('/')]
  THomeController = class(TMVCController)
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function Index: String;
  end;

implementation

function THomeController.Index: String;
begin
  Result :=
    '<h3>Chapter 11 - ActiveRecord in Depth</h3>' +
    '<p><small>dmvcframework-' + DMVCFRAMEWORK_VERSION + '</small></p>' +
    '<ul>' +
    '<li>GET    /api/customers</li>' +
    '<li>POST   /api/customers</li>' +
    '<li>PATCH  /api/customers/{id}</li>' +
    '<li>DELETE /api/customers/{id}</li>' +
    '<li>POST   /api/customers/{id}/restore</li>' +
    '<li>GET    /api/customers/deleted</li>' +
    '<li>GET    /api/customers/recent</li>' +
    '<li>GET    /api/books/{id}</li>' +
    '<li>POST   /api/books</li>' +
    '<li>PUT    /api/books/{id}</li>' +
    '<li>GET    /api/notices/overdue</li>' +
    '<li>GET    /api/notices/reservations</li>' +
    '<li>POST   /api/notices/overdue</li>' +
    '<li>PUT    /api/books/{id}/tags/{tag}</li>' +
    '<li>GET    /api/diagnostics/guards</li>' +
    '</ul>';
end;

end.
