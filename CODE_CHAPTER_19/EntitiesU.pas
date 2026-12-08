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
  MVCFramework.Nullables,
  MVCFramework.Validation,
  MVCFramework.Validators;

type
  [MVCNameCase(ncSnakeCase)]
  TTodo = class(TMVCValidatable)
  private
    fID: Integer;
    fTitle: String;
    fDone: Boolean;
    fDueDate: NullableTDate;
  public
    property ID: Integer read fID write fID;

    [MVCRequired]
    [MVCMinLength(3)]
    [MVCMaxLength(80)]
    property Title: String read fTitle write fTitle;

    property Done: Boolean read fDone write fDone;

    property DueDate: NullableTDate read fDueDate write fDueDate;

    procedure OnValidate(
      const AErrors: PMVCValidationErrors); override;
  end;

implementation

uses
  System.SysUtils, System.Character;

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
