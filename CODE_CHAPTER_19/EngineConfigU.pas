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
  Controllers.TodoU,
  System.IOUtils,
  TemplatePro,
  MVCFramework.View.Renderers.TemplatePro,
  MVCFramework.Commons,
  MVCFramework.Middleware.StaticFiles,
  MVCFramework.Middleware.Redirect,
  MVCFramework.Middleware.Compression,
  System.SysUtils;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  LWwwPath: string;
begin
  // Static files path (www folder at same level as executable)
  LWwwPath := TPath.Combine(AppPath, 'www');

  // Controllers
  AEngine.AddController(TTodoController);
  // Controllers - END

  // Server Side View
  AEngine.SetViewEngine(TMVCTemplateProViewEngine);
  // Server Side View - END

  // Middleware
  AEngine.AddMiddleware(
    TMVCRedirectMiddleware.Create(['/'], '/web'));
  AEngine.AddMiddleware(
    TMVCStaticFilesMiddleware.Create('/static', LWwwPath));
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
  // Middleware - END

  // Browser requests get the HTML error view; API clients get RFC 7807
  // problem+json. ehShowDetails leaks the exception message in DEBUG only.
  AEngine.UseExceptionHandler('error', 'HtmxTodo',
    {$IFDEF DEBUG}[ehShowDetails]{$ELSE}[]{$ENDIF});
end;

end.
