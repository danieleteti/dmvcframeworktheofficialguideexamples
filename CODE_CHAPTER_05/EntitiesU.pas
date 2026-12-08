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
  System.Generics.Collections,
  MVCFramework.Serializer.Commons,
  MVCFramework.Validation,
  MVCFramework.Validators;

type
  [MVCNameCase(ncSnakeCase)]
  TAddress = class
  private
    fStreet: String;
    fCity: String;
    fZipCode: String;
  public
    [MVCRequired]
    [MVCMaxLength(80)]
    property Street: String read fStreet write fStreet;

    [MVCRequired]
    property City: String read fCity write fCity;

    [MVCPattern('^\d{5}(-\d{4})?$',
      'ZIP code must be 12345 or 12345-6789')]
    property ZipCode: String read fZipCode write fZipCode;
  end;

  [MVCNameCase(ncSnakeCase)]
  TPhone = class
  private
    fLabel: String;
    fNumber: String;
  public
    [MVCRequired]
    property &Label: String read fLabel write fLabel;

    [MVCPattern('^\+?[1-9]\d{6,14}$',
      'Phone must be a valid international number')]
    property Number: String read fNumber write fNumber;
  end;

  [MVCNameCase(ncSnakeCase)]
  TPerson = class(TMVCValidatable)
  private
    fFirstName: String;
    fLastName: String;
    fEmail: String;
    fAge: Integer;
    fTaxCode: String;
    fPassword: String;
    fConfirmPassword: String;
    fAddress: TAddress;
    fPhones: TObjectList<TPhone>;
  public
    constructor Create;
    destructor Destroy; override;

    [MVCRequired]
    [MVCMinLength(2)]
    [MVCMaxLength(40)]
    property FirstName: String read fFirstName write fFirstName;

    [MVCRequired]
    [MVCMinLength(2)]
    [MVCMaxLength(40)]
    property LastName: String read fLastName write fLastName;

    [MVCRequired]
    [MVCEmail]
    property Email: String read fEmail write fEmail;

    [MVCRange(18, 120, 'Age must be between 18 and 120')]
    property Age: Integer read fAge write fAge;

    [MVCITCodiceFiscale]
    property TaxCode: String read fTaxCode write fTaxCode;

    [MVCRequired]
    [MVCMinLength(8)]
    [MVCCompareField('ConfirmPassword',
      'Password and ConfirmPassword must match')]
    property Password: String read fPassword write fPassword;

    property ConfirmPassword: String
      read fConfirmPassword write fConfirmPassword;

    [MVCRequired]
    property Address: TAddress read fAddress write fAddress;

    property Phones: TObjectList<TPhone> read fPhones write fPhones;

    procedure OnValidate(
      const AErrors: PMVCValidationErrors); override;
  end;

implementation

uses
  System.SysUtils;

constructor TPerson.Create;
begin
  inherited Create;
  fAddress := TAddress.Create;
  fPhones := TObjectList<TPhone>.Create(True);
end;

destructor TPerson.Destroy;
begin
  fAddress.Free;
  fPhones.Free;
  inherited;
end;

procedure TPerson.OnValidate(const AErrors: PMVCValidationErrors);
begin
  inherited;
  if fEmail.ToLower.StartsWith(
       fFirstName.ToLower + '.' + fLastName.ToLower + '@') and
     (not fEmail.ToLower.EndsWith('@bittime.it')) then
    AErrors.Add('Email',
      'A name-based address is allowed only on @bittime.it');
end;

end.
