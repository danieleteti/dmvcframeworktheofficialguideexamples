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
  Controllers.ProductsU,
  MVCFramework.Commons,
  MVCFramework.Middleware.ActiveRecord,
  MVCFramework.Middleware.Compression,
  ConnectionU,
  System.SysUtils;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  // Controllers
  AEngine.AddController(TProductsController);
  // Controllers - END

  // Middleware
  // The ActiveRecord middleware binds the named SQLite connection
  // to each request, so TMVCActiveRecord.CurrentConnection (and
  // therefore the repository) always has a live connection.
  AEngine.AddMiddleware(
    TMVCActiveRecordMiddleware.Create(CON_DEF_NAME, ''));
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
  // Middleware - END
end;

end.
