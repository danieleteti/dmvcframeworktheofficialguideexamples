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
  Controllers.WebU,
  System.IOUtils,
  MVCFramework.View.Renderers.TemplatePro,
  MVCFramework.Commons,
  MVCFramework.Middleware.Redirect,
  MVCFramework.Middleware.StaticFiles,
  MVCFramework.Middleware.Compression,
  System.SysUtils;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  LWwwPath: string;
begin
  // Static files live in a www folder next to the executable.
  LWwwPath := TPath.Combine(AppPath, 'www');

  // Controllers
  AEngine.AddController(TWebController);

  // Server-side view engine: TemplatePro renders the .html templates
  // found under the ViewPath ('templates' by default).
  AEngine.SetViewEngine(TMVCTemplateProViewEngine);

  // Middleware
  AEngine.AddMiddleware(
    TMVCRedirectMiddleware.Create(['/'], '/web'));
  AEngine.AddMiddleware(
    TMVCStaticFilesMiddleware.Create('/static', LWwwPath));
  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);

  // Browser requests get the HTML 'error' view; API clients would get
  // RFC 7807 problem+json. ehShowDetails leaks the exception message in
  // DEBUG only.
  AEngine.UseExceptionHandler('error', 'TemplateProSite',
    {$IFDEF DEBUG}[ehShowDetails]{$ELSE}[]{$ENDIF});
end;

end.
