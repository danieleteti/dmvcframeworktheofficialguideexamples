// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.WebU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  ServicesU,
  System.Generics.Collections;

type
  [MVCPath('/web')]
  TWebController = class(TMVCController)
  private
    fHeroes: IHeroesService;
  protected
    procedure OnBeforeAction(Context: TWebContext;
      const AActionName: string; var Handled: Boolean); override;
  public
    [MVCInject]
    constructor Create(HeroesService: IHeroesService); reintroduce;

    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function Index: String;

    [MVCPath('/heroes')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function Heroes: String;

    [MVCPath('/heroes/($ID)')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function HeroDetail(const ID: Integer): String;
  end;

implementation

uses
  System.SysUtils,
  System.DateUtils,
  EntitiesU,
  TemplateProHelpersU;

constructor TWebController.Create(HeroesService: IHeroesService);
begin
  inherited Create;
  fHeroes := HeroesService;
end;

procedure TWebController.OnBeforeAction(Context: TWebContext;
  const AActionName: string; var Handled: Boolean);
var
  lLang: String;
begin
  inherited;

  // Language selection: ?lang=it switches the page to Italian, anything
  // else (including no parameter) stays on English. The "t" filter reads
  // CurrentLang while rendering.
  lLang := Context.Request.QueryStringParam('lang').ToLower;
  if lLang <> 'it' then
    lLang := 'en';
  CurrentLang := lLang;

  // Global ViewData: available to every view, set once per request. The
  // baselayout uses these for the header, the footer and the language
  // switch links.
  ViewData['app_name'] := 'TemplateProSite';
  ViewData['dmvc_version'] := DMVCFRAMEWORK_VERSION;
  ViewData['current_year'] := YearOf(Now);
  ViewData['lang'] := lLang;
  ViewData['page_id'] := AActionName.ToLower;
end;

function TWebController.Index: String;
begin
  ViewData['current_date'] :=
    FormatDateTime('dddd, dd mmmm yyyy', Now);
  Result := RenderView('home/index');
end;

function TWebController.Heroes: String;
begin
  // The list is handed to the view through ViewData. The view engine
  // owns it for the duration of the render and frees it afterwards.
  ViewData['heroes'] := fHeroes.GetAll;
  Result := RenderView('heroes/list');
end;

function TWebController.HeroDetail(const ID: Integer): String;
var
  lHero: THero;
begin
  lHero := fHeroes.GetByID(ID);
  if lHero = nil then
    raise EMVCException.Create(HTTP_STATUS.NotFound,
      'No hero with id ' + ID.ToString);
  ViewData['hero'] := lHero;
  Result := RenderView('heroes/detail');
end;

end.
