// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit EntitiesU;

interface

uses
  MVCFramework.Serializer.Commons,
  MVCFramework.Validation,
  MVCFramework.Validators;

type
  // The Todo entity. It is also the form DTO: it carries the same
  // validators we met in Chapter 5, so the server can validate the
  // text the user typed before storing it. Inheriting from
  // TMVCValidatable lets the framework call OnValidate after the
  // attribute-based validators have run.
  [MVCNameCase(ncSnakeCase)]
  TTodo = class(TMVCValidatable)
  private
    fID: Integer;
    fTitle: String;
    fDone: Boolean;
  public
    property ID: Integer read fID write fID;

    [MVCRequired]
    [MVCMinLength(3)]
    [MVCMaxLength(80)]
    property Title: String read fTitle write fTitle;

    property Done: Boolean read fDone write fDone;

    // Object-level rule: a title made only of digits is rejected.
    // This needs the whole value, so it lives here rather than in a
    // single property attribute.
    procedure OnValidate(
      const AErrors: PMVCValidationErrors); override;
  end;

implementation

uses
  System.SysUtils, System.Character;

{ TTodo }

procedure TTodo.OnValidate(const AErrors: PMVCValidationErrors);
var
  lChar: Char;
  lAllDigits: Boolean;
begin
  inherited;
  if fTitle.Trim.IsEmpty then
    Exit;
  lAllDigits := True;
  for lChar in fTitle.Trim do
    if not lChar.IsDigit then
    begin
      lAllDigits := False;
      Break;
    end;
  if lAllDigits then
    AErrors.Add('Title', 'A todo needs a real title, not just numbers');
end;

end.
