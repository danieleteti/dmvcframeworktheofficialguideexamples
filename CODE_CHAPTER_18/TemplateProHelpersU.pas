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

// Custom TemplatePro filters for the TemplateProSite example.
//
//   yesno   : turns a Boolean into a human label ("Yes"/"No").
//   t       : translate, looks a key up in a dictionary for the
//             requested language. Drives the Localization section.
//
// Filters are registered once, in TemplateProContextConfigure, through
// TTProConfiguration.OnContextConfiguration.

interface

uses
  System.Rtti,
  TemplatePro,
  TemplatePro.Types;

procedure TemplateProContextConfigure;

// The current language for the request being rendered. The web controller
// sets it in OnBeforeAction from the "lang" query string; the "t" filter
// reads it. One value per request is enough here because RunAndWait serves
// each request to completion on its own thread.
threadvar
  CurrentLang: String;

implementation

uses
  System.SysUtils,
  System.Generics.Collections;

var
  gDictionary: TDictionary<String, String>;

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
    // Missing key: fall back to the raw key so the gap is visible.
    Result := Value.AsString;
end;

procedure BuildDictionary;
begin
  gDictionary := TDictionary<String, String>.Create;

  // English
  gDictionary.Add('en.heroes_title', 'Heroes');
  gDictionary.Add('en.heroes_intro',
    'The roster below is rendered entirely on the server.');
  gDictionary.Add('en.col_alias', 'Alias');
  gDictionary.Add('en.col_realname', 'Real name');
  gDictionary.Add('en.col_team', 'Team');
  gDictionary.Add('en.col_active', 'Active');
  gDictionary.Add('en.details', 'Details');
  gDictionary.Add('en.back', 'Back to the list');

  // Italian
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

procedure TemplateProContextConfigure;
begin
  BuildDictionary;
  TTProConfiguration.OnContextConfiguration :=
    procedure(const CompiledTemplate: ITProCompiledTemplate)
    begin
      CompiledTemplate.AddFilter('yesno', FilterYesNo);
      CompiledTemplate.AddFilter('t', FilterTranslate);
    end;
end;

initialization

finalization
  gDictionary.Free;

end.
