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
  System.Generics.Collections;

type
  [MVCNameCase(ncCamelCase)]
  TSkill = class
  private
    fName: String;
    fLevel: Integer;
  public
    property Name: String read fName write fName;
    property Level: Integer read fLevel write fLevel;
  end;

  [MVCNameCase(ncCamelCase)]
  TAgent = class
  private
    fCodeName: String;
    fRealName: String;
    [MVCOwned]
    fPrimarySkill: TSkill;
    [MVCOwned(TSkill)]
    fOtherSkills: TObjectList<TSkill>;
  public
    constructor Create;
    destructor Destroy; override;
    property CodeName: String read fCodeName write fCodeName;
    property RealName: String read fRealName write fRealName;
    [MVCOwned]
    property PrimarySkill: TSkill read fPrimarySkill;
    [MVCOwned(TSkill)]
    property OtherSkills: TObjectList<TSkill> read fOtherSkills;
  end;

  [MVCNameCase(ncCamelCase)]
  TGadget = class
  private
    fId: TGUID;
    fLegacyId: TGUID;
    fName: String;
  public
    property Id: TGUID read fId write fId;
    [MVCGuidSerialization(gstBraces)]
    property LegacyId: TGUID read fLegacyId write fLegacyId;
    property Name: String read fName write fName;
  end;

  [MVCNameCase(ncCamelCase)]
  TMission = class
  private
    fName: String;
    fActivatedOn: TDateTime;
    fRetiredOn: NullableTDateTime;
    fPrecisionFactor: Single;
  public
    property Name: String read fName write fName;
    property ActivatedOn: TDateTime read fActivatedOn write fActivatedOn;
    property RetiredOn: NullableTDateTime read fRetiredOn write fRetiredOn;
    property PrecisionFactor: Single read fPrecisionFactor
      write fPrecisionFactor;
  end;

  [MVCNameCase(ncCamelCase)]
  THero = class
  private
    fName: String;
    fCallSign: NullableString;
    fSidekick: THero;
  public
    destructor Destroy; override;
    property Name: String read fName write fName;
    property CallSign: NullableString read fCallSign write fCallSign;
    [MVCOwned]
    property Sidekick: THero read fSidekick write fSidekick;
  end;

  [MVCNameCase(ncCamelCase)]
  TTelemetry = class
  private
    fAltitude: NullableInt32;
    fTicks: Int64;
    fHeading: UInt16;
  public
    property Altitude: NullableInt32 read fAltitude write fAltitude;
    property Ticks: Int64 read fTicks write fTicks;
    property Heading: UInt16 read fHeading write fHeading;
  end;

implementation

constructor TAgent.Create;
begin
  inherited Create;
  fPrimarySkill := TSkill.Create;
  fOtherSkills := TObjectList<TSkill>.Create(True);
end;

destructor TAgent.Destroy;
begin
  fOtherSkills.Free;
  fPrimarySkill.Free;
  inherited;
end;

destructor THero.Destroy;
begin
  fSidekick.Free;
  inherited;
end;

end.
