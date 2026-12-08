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
  MVCFramework.Filters,
  MVCFramework.Filters.ActiveRecord,
  Controllers.HomeU,
  Controllers.BooksU,
  Controllers.LendingsU,
  ConnectionU,
  EntitiesU,
  AuthorsProcessorU;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  AEngine.AddController(THomeController);
  AEngine.AddController(TBooksController);
  AEngine.AddController(TLendingsController);

  ActiveRecordMappingRegistry.AddEntity('authors', TAuthor);
  ActiveRecordMappingRegistry.AddEntityProcessor('authors',
    TAuthorsProcessor.Create);
  ActiveRecordMappingRegistry.AddEntity('booktags', TBookTag);
  AEngine.AddController(TMVCActiveRecordController, '/api/entities');

  AEngine.AddController(TMVCActiveRecordController,
    function: TMVCController
    begin
      Result := TMVCActiveRecordController.Create(
        function(Context: TWebContext; aClass: TMVCActiveRecordClass;
          aAction: TMVCActiveRecordAction): Boolean
        begin
          Result := (aAction = TMVCActiveRecordAction.Retrieve) or
                    Context.LoggedUser.Roles.Contains('admin');
        end);
    end, '/api/guarded-entities');

  AEngine.Use(ActiveRecordHTTPFilter(CON_DEF_NAME, ''));

  AEngine.Use(CompressionHTTPFilter());
end;

end.
