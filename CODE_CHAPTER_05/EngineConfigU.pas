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
  Controllers.PeopleU,
  MVCFramework.Commons,
  MVCFramework.Middleware.CORS,
  MVCFramework.Middleware.Compression;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  // Controllers
  AEngine.AddController(THomeController);
  AEngine.AddController(TPeopleController);
  // Controllers - END

  // Middleware
  // This chapter is about validation, so the endpoint is left open:
  // no JWT here. Authentication is covered in Chapter 12.
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
  AEngine.AddMiddleware(TMVCCORSMiddleware.Create);
  // Middleware - END
end;

end.
