// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit TemplateProHelpersU;

interface

uses
  System.Rtti,
  TemplatePro,
  TemplatePro.Types;

procedure TemplateProContextConfigure;

threadvar
  CurrentLang: String;

implementation

uses
  System.SysUtils,
  System.IOUtils,
  System.Generics.Collections,
  MVCFramework.Commons,
  MVCFramework.DotEnv;

var
  gDictionary: TDictionary<String, String>;
  gStoredTemplates: TDictionary<String, String>;

function FilterYesNo(const Value: TValue;
  const Parameters: TArray<TFilterParameter>): TValue;
begin
  if Value.AsBoolean then
    Result := 'Yes'
  else
    Result := 'No';
end;

function FilterTranslate(const Value: TValue;
  const Parameters: TArray<TFilterParameter>): TValue;
var
  lLang: String;
  lKey: String;
  lTranslated: String;
begin
  lLang := CurrentLang;
  if lLang.IsEmpty then
    lLang := 'en';
  lKey := lLang + '.' + Value.AsString;
  if gDictionary.TryGetValue(lKey, lTranslated) then
    Result := lTranslated
  else
    Result := Value.AsString;
end;

procedure BuildDictionary;
begin
  gDictionary := TDictionary<String, String>.Create;

  gDictionary.Add('en.heroes_title', 'Heroes');
  gDictionary.Add('en.heroes_intro',
    'The roster below is rendered entirely on the server.');
  gDictionary.Add('en.col_alias', 'Alias');
  gDictionary.Add('en.col_realname', 'Real name');
  gDictionary.Add('en.col_team', 'Team');
  gDictionary.Add('en.col_active', 'Active');
  gDictionary.Add('en.details', 'Details');
  gDictionary.Add('en.back', 'Back to the list');

  gDictionary.Add('it.heroes_title', 'Eroi');
  gDictionary.Add('it.heroes_intro',
    'L''elenco qui sotto e'' generato interamente dal server.');
  gDictionary.Add('it.col_alias', 'Pseudonimo');
  gDictionary.Add('it.col_realname', 'Nome reale');
  gDictionary.Add('it.col_team', 'Squadra');
  gDictionary.Add('it.col_active', 'Attivo');
  gDictionary.Add('it.details', 'Dettagli');
  gDictionary.Add('it.back', 'Torna all''elenco');
end;

procedure BuildStoredTemplates;
begin
  gStoredTemplates := TDictionary<String, String>.Create;
  gStoredTemplates.Add('cms/announcement',
    '<div class="alert alert-info">Recruiting day on Saturday. ' +
    'Bring your own cape, {{:app_name}} provides the coffee.</div>');
end;

procedure TemplateProContextConfigure;
var
  lViewPath: string;
begin
  BuildDictionary;
  BuildStoredTemplates;

  lViewPath := dotEnv.Env('dmvc.view_path',
    TPath.Combine(AppPath, 'templates'));
  if not TDirectory.Exists(lViewPath) then
    lViewPath := TPath.Combine(AppPath, lViewPath);
  lViewPath := TPath.GetFullPath(lViewPath);

  TTProConfiguration.OnContextConfiguration :=
    procedure(const CompiledTemplate: ITProCompiledTemplate)
    begin
      CompiledTemplate.IncludeRootPath := lViewPath;
      CompiledTemplate.AddFilter('yesno', FilterYesNo);
      CompiledTemplate.AddFilter('t', FilterTranslate);
    end;

  TTProConfiguration.OnGetTemplate :=
    procedure(const TemplateName: string; var TemplateContent: string;
      var Handled: Boolean)
    begin
      Handled := gStoredTemplates.TryGetValue(TemplateName,
        TemplateContent);
    end;
end;

initialization

finalization
  gStoredTemplates.Free;
  gDictionary.Free;

end.
