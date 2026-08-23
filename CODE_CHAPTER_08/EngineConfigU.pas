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
  Controllers.BooksU,
  MVCFramework.Commons,
  MVCFramework.Middleware.CORS,
  MVCFramework.Middleware.Compression,
  System.SysUtils;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  // Controllers
  AEngine.AddController(TBooksController);
  // Controllers - END

  // Middleware
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
  AEngine.AddMiddleware(TMVCCORSMiddleware.Create);
  // Middleware - END
end;

end.
