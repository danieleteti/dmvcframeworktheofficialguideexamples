// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.DemoU;

interface

uses
  MVCFramework,
  MVCFramework.Commons;

type
  [MVCPath('/web/demo')]
  TDemoController = class(TMVCController)
  public
    [MVCPath('/filters')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function Filters: String;

    [MVCPath('/override')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function OverrideBuiltIn: String;

    [MVCPath('/circular')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function Circular: String;

    [MVCPath('/deep')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function Deep: String;

    [MVCPath('/expr-error')]
    [MVCHTTPMethod([httpGET])]
    [MVCProduces(TMVCMediaType.TEXT_PLAIN)]
    function ExprError: String;
  end;

implementation

uses
  System.SysUtils,
  System.Rtti,
  System.Generics.Collections,
  Data.DB,
  FireDAC.Comp.Client,
  TemplatePro,
  TemplatePro.Types,
  EntitiesU,
  ServicesU;

function TDemoController.Filters: String;
var
  lHeroes: TObjectList<THero>;
  lService: IHeroesService;
  lTeams: TFDMemTable;
begin
  lService := THeroesService.Create;
  lHeroes := lService.GetAll;
  lTeams := TFDMemTable.Create(nil);
  try
    lTeams.FieldDefs.Add('name', ftString, 30);
    lTeams.CreateDataSet;
    lTeams.AppendRecord(['Avengers']);
    lTeams.AppendRecord(['Defenders']);
    lTeams.First;
    ViewData['teams'] := lTeams;
    ViewData['heroes'] := lHeroes;
    ViewData['notes'] := 'Strongest there is.'#10'Not <angry>.';
    ViewData['html'] := '<p>Hello <b>world</b></p>';
    ViewData['padded'] := '  padded  ';
    ViewData['one'] := 1;
    ViewData['three'] := 3;
    ViewData['zero'] := 0;
    ViewData['width'] := 12;
    ViewData['price'] := 19.5;
    ViewData['qty'] := 3;
    ViewData['iso'] := '2024-08-20T10:00:00';
    ViewData['field_name'] := 'RealName';
    ViewData['hero'] := lHeroes[0];
    Result := RenderView('demo/filters');
  finally
    lTeams.Free;
    lHeroes.Free;
  end;
end;

function TDemoController.OverrideBuiltIn: String;
begin
  ViewData['name'] := 'tony stark';
  Result := RenderView('demo/override',
    procedure(const TemplateRenderInstance: TObject)
    var
      lTemplate: ITProCompiledTemplate;
    begin
      if not Supports(TemplateRenderInstance, ITProCompiledTemplate, lTemplate) then
        raise Exception.Create('Not a TemplatePro template');
      lTemplate.AddFilter('capitalize',
        function(const Value: TValue;
          const Parameters: TArray<TFilterParameter>): TValue
        begin
          Result := '[' + Value.AsString + ']';
        end);
    end);
end;

function TDemoController.Circular: String;
begin
  Result := RenderView('demo/circular_a');
end;

function TDemoController.Deep: String;
begin
  Result := RenderView('demo/deep');
end;

function TDemoController.ExprError: String;
begin
  ViewData['zero'] := 0;
  Result := RenderView('demo/expr_error');
end;

end.
