// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit EngineConfigU;

interface

uses
  MVCFramework;

procedure ConfigureEngine(AEngine: TMVCEngine);

implementation

uses
  System.SysUtils,
  MVCFramework.Commons,
  MVCFramework.ActiveRecord,
  MVCFramework.ActiveRecordController,
  MVCFramework.Middleware.ActiveRecord,
  MVCFramework.Middleware.Compression,
  Controllers.HomeU,
  Controllers.BooksU,
  Controllers.LendingsU,
  ConnectionU,
  EntitiesU;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  // Hand-written CRUD controllers (functional actions).
  AEngine.AddController(THomeController);
  AEngine.AddController(TBooksController);
  AEngine.AddController(TLendingsController);

  // "CRUD for free": authors are exposed through the built-in
  // TMVCActiveRecordController. No action is written by hand.
  // It serves /api/entities/authors out of the registry below.
  ActiveRecordMappingRegistry.AddEntity('authors', TAuthor);
  // Same treatment for an entity whose key spans two columns: the
  // controller addresses one row as /api/entities/booktags/[15,"poetry"].
  ActiveRecordMappingRegistry.AddEntity('booktags', TBookTag);
  // Registered without an authorization function, which means every
  // registered entity is readable AND writable by anyone who reaches the
  // port. That is fine for a local demo and is a hole in production.
  AEngine.AddController(TMVCActiveRecordController, '/api/entities');

  // The same controller registered the way a deployed service must do it:
  // a function that decides, per request, per entity and per action, who
  // is allowed. With no authentication in this chapter nobody carries the
  // admin role, so the reads succeed and every write comes back 403.
  AEngine.AddController(TMVCActiveRecordController,
    function: TMVCController
    begin
      Result := TMVCActiveRecordController.Create(
        function(Context: TWebContext; aClass: TMVCActiveRecordClass;
          aAction: TMVCActiveRecordAction): Boolean
        begin
          // Reads for anyone, writes only for admins.
          Result := (aAction = TMVCActiveRecordAction.Retrieve) or
                    Context.LoggedUser.Roles.Contains('admin');
        end);
    end, '/api/guarded-entities');

  // The REQUIRED middleware: it opens (and releases) the
  // ActiveRecord connection around every request. Without it,
  // every action would fail with "no connection".
  AEngine.AddMiddleware(
    TMVCActiveRecordMiddleware.Create(CON_DEF_NAME, ''));

  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
end;

end.
