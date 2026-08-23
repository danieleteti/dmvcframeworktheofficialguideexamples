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
  Controllers.LibraryU,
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
  AEngine.AddController(TLibraryController);
  // Controllers - END

  // Middleware
  // The ActiveRecord middleware leases a pooled connection (registered in
  // BootConfigU) as the default ActiveRecord connection for the duration
  // of each request, and releases it afterwards. The empty file name
  // tells the middleware NOT to look for an FDConnectionDefs.ini, because
  // the definition was created programmatically.
  AEngine.AddMiddleware(
    TMVCActiveRecordMiddleware.Create(CON_DEF_NAME, ''));
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
  AEngine.AddMiddleware(TMVCCORSMiddleware.Create);
  // Middleware - END
end;

end.
