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
    function FormField(const AName: String): String;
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

    [MVCPath('/roster')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function Roster([MVCFromQueryString('page', 1)] Page: Integer): String;

    [MVCPath('/help')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function Help(
      [MVCFromQueryString('topic', 'layouts')] const Topic: String): String;

    [MVCPath('/proposals/new')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function NewProposal(
      [MVCFromQueryString('sent', '')] const Sent: String): String;

    [MVCPath('/proposals/new')]
    [MVCHTTPMethod([httpPOST])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function CreateProposal: IMVCResponse;

    [MVCPath('/proposals/auto')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_HTML)]
    function AutoProposal: String;
  end;

implementation

uses
  System.SysUtils,
  System.DateUtils,
  System.Math,
  System.NetEncoding,
  JsonDataObjects,
  MVCFramework.ActiveRecord,
  MVCFramework.Validation,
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

  lLang := Context.Request.QueryStringParam('lang').ToLower;
  if lLang <> 'it' then
    lLang := 'en';
  CurrentLang := lLang;

  ViewData['app_name'] := 'TemplateProSite';
  ViewData['dmvc_version'] := DMVCFRAMEWORK_VERSION;
  ViewData['current_year'] := YearOf(Now);
  ViewData['lang'] := lLang;
  ViewData['page_id'] := AActionName.ToLower;
end;

function TWebController.Index: String;
begin
  ViewData['current_date'] :=
    FormatDateTime('dddd, dd mmmm yyyy', Now,
      TFormatSettings.Create('en-US'));
  Result := RenderView('home/index');
end;

function TWebController.Heroes: String;
var
  lHeroes: TObjectList<THero>;
begin
  lHeroes := fHeroes.GetAll;
  try
    ViewData['heroes'] := lHeroes;
    Result := RenderView('heroes/list');
  finally
    lHeroes.Free;
  end;
end;

function TWebController.HeroDetail(const ID: Integer): String;
var
  lHero: THero;
begin
  lHero := fHeroes.GetByID(ID);
  if lHero = nil then
    raise EMVCException.Create(HTTP_STATUS.NotFound,
      'No hero with id ' + ID.ToString);
  try
    ViewData['hero'] := lHero;
    Result := RenderView('heroes/detail');
  finally
    lHero.Free;
  end;
end;

const
  SITEMAP =
    '{"items": [' +
    '  {"label": "Home", "url": "/web"},' +
    '  {"label": "Heroes", "url": "/web/heroes", "children": [' +
    '    {"label": "Roster", "url": "/web/roster", "children": [' +
    '      {"label": "Page 2", "url": "/web/roster?page=2"}]},' +
    '    {"label": "Propose a hero", "url": "/web/proposals/new"}]},' +
    '  {"label": "Help", "url": "/web/help"}]}';

function TWebController.Roster(Page: Integer): String;
const
  PAGE_SIZE = 3;
var
  lHeroes, lPageHeroes: TObjectList<THero>;
  lSitemap: TJsonObject;
  lPageCount, I: Integer;
begin
  lHeroes := fHeroes.GetAll;
  lPageHeroes := TObjectList<THero>.Create(False);
  lSitemap := TJsonObject.Parse(SITEMAP) as TJsonObject;
  try
    lPageCount := (lHeroes.Count + PAGE_SIZE - 1) div PAGE_SIZE;
    Page := EnsureRange(Page, 1, lPageCount);
    for I := (Page - 1) * PAGE_SIZE to
      Min(Page * PAGE_SIZE, lHeroes.Count) - 1 do
      lPageHeroes.Add(lHeroes[I]);
    ViewData['heroes'] := lHeroes;
    ViewData['page_heroes'] := lPageHeroes;
    ViewData['page'] := Page;
    ViewData['page_count'] := lPageCount;
    ViewData['sitemap'] := lSitemap;
    Result := RenderView('heroes/roster');
  finally
    lSitemap.Free;
    lPageHeroes.Free;
    lHeroes.Free;
  end;
end;

function TWebController.Help(const Topic: String): String;
begin
  ViewData['topic'] := Topic;
  Result := RenderView('help/index');
end;

function TWebController.NewProposal(const Sent: String): String;
var
  lProposal: THeroProposal;
begin
  lProposal := THeroProposal.Create;
  try
    lProposal.Team := 'Avengers';
    lProposal.Active := True;
    ViewData['formModel'] := lProposal;
    ViewData['teams'] := Teams;
    ViewData['sent'] := Sent;
    Result := RenderView('proposals/new');
  finally
    lProposal.Free;
  end;
end;

function TWebController.FormField(const AName: String): String;
begin
  if not Context.Request.ContentFields.TryGetValue(AName.ToLower, Result) then
    Result := '';
end;

function TWebController.CreateProposal: IMVCResponse;
var
  lProposal: THeroProposal;
  lPage: TMVCHTMLResponse;
begin
  lProposal := THeroProposal.Create;
  try
    lProposal.Alias := FormField('Alias').Trim;
    lProposal.RealName := FormField('RealName').Trim;
    lProposal.Team := FormField('Team');
    lProposal.Notes := FormField('Notes');
    lProposal.Active := SameText(FormField('Active'), 'true');
    try
      lProposal.Validate(TMVCEntityAction.eaCreate);
    except
      on E: EMVCValidationException do
      begin
        ViewData['formModel'] := lProposal;
        ViewData['formErrors'] := E.ValidationErrors;
        ViewData['teams'] := Teams;
        lPage := TMVCHTMLResponse.Create;
        Result := lPage;
        lPage.StatusCode := HTTP_STATUS.UnprocessableEntity;
        lPage.HTMLBody := RenderView('proposals/new');
        Exit;
      end;
    end;
    Result := RedirectResponse('/web/proposals/new?sent=' +
      TNetEncoding.URL.Encode(lProposal.Alias));
  finally
    lProposal.Free;
  end;
end;

function TWebController.AutoProposal: String;
var
  lProposal: THeroProposal;
begin
  lProposal := THeroProposal.Create;
  try
    ViewData['formModel'] := lProposal;
    Result := RenderView('proposals/auto');
  finally
    lProposal.Free;
  end;
end;

end.
