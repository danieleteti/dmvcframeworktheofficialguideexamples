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
  Controllers.HomeU,
  Controllers.CatalogU,
  BootConfigU,
  MVCFramework.Commons,
  MVCFramework.Middleware.CORS,
  MVCFramework.Middleware.Compression,
  MVCFramework.Middleware.ActiveRecord,
  System.SysUtils;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  // Controllers
  AEngine.AddController(THomeController);
  AEngine.AddController(TCatalogController);
  // Controllers - END

  // Middleware
  // As in Chapter 10: the ActiveRecord middleware leases a pooled connection
  // for the duration of each request. The empty file name tells it not to
  // look for an FDConnectionDefs.ini, because the definition is created in
  // code by BootConfigU.
  AEngine.AddMiddleware(
    TMVCActiveRecordMiddleware.Create(CON_DEF_NAME, ''));
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
  AEngine.AddMiddleware(TMVCCORSMiddleware.Create);
  // Middleware - END
end;

end.
