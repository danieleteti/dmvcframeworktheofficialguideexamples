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
  // A single skill, used as an owned child object.
  [MVCNameCase(ncCamelCase)]
  TSkill = class
  private
    fName: String;
    fLevel: Integer;
  public
    property Name: String read fName write fName;
    property Level: Integer read fLevel write fLevel;
  end;

  // An agent owning one TSkill and a list of TSkill. The MVCOwned
  // attribute tells the serializer the children belong to the agent,
  // so they are serialized inline and freed with the parent.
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

  // Demonstrates the TGUID breaking change. The default format is
  // dashes-only (RFC 4122); LegacyId is pinned to the braced form
  // with [MVCGuidSerialization(gstBraces)].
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

  // Demonstrates the zero-TDateTime breaking change. ActivatedOn is a
  // plain TDateTime: when left at 0 it serializes as the 1899-12-30
  // epoch. RetiredOn is a NullableTDateTime: when not set it serializes
  // as JSON null.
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

  // Demonstrates MVCSerializeNulls. CallSign is a NullableString left
  // empty on purpose; Sidekick is a nil object reference.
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

implementation

{ TAgent }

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

{ THero }

destructor THero.Destroy;
begin
  fSidekick.Free;
  inherited;
end;

end.
