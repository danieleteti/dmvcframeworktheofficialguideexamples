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
  Controllers.DemoU,
  System.IOUtils,
  MVCFramework.View.Renderers.TemplatePro,
  MVCFramework.View.Renderers.TemplatePro.ActiveRecord,
  MVCFramework.Commons,
  MVCFramework.Filters,
  System.SysUtils;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  LWwwPath: string;
begin
  LWwwPath := TPath.Combine(AppPath, 'www');

  AEngine.AddController(TWebController);
  AEngine.AddController(TDemoController);

  AEngine.SetViewEngine(TMVCTemplateProViewEngine);

  AEngine.Use(RedirectHTTPFilter(['/'], '/web'));
  AEngine.Use(FileServerBundle('/static', LWwwPath));

  AEngine.UseExceptionHandler('error', 'TemplateProSite',
    {$IFDEF DEBUG}[ehShowDetails]{$ELSE}[]{$ENDIF});
end;

end.
