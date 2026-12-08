// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit AgentRangeU;

interface

uses
  EntitiesU;

type
  TEnumerableBase = class(TInterfacedObject, IEnumerable)
  protected
    function IEnumerable.GetEnumerator = GetNonGenericEnumerator;
    function GetNonGenericEnumerator: IEnumerator; virtual; abstract;
  end;

  TEnumeratorBase = class(TInterfacedObject, IEnumerator)
  protected
    function IEnumerator.GetCurrent = GetCurrentObject;
    function GetCurrentObject: TObject; virtual; abstract;
    function MoveNext: Boolean; virtual; abstract;
    procedure Reset; virtual; abstract;
  end;

  TAgentRangeEnumerator = class(TEnumeratorBase, IEnumerator<TAgent>)
  private
    fNext, fLast: Integer;
    fCurrent: TAgent;
  protected
    function GetCurrent: TAgent;
    function GetCurrentObject: TObject; override;
    function MoveNext: Boolean; override;
    procedure Reset; override;
  public
    constructor Create(const ALast: Integer);
  end;

  TAgentRange = class(TEnumerableBase, IEnumerable<TAgent>)
  private
    fCount: Integer;
  protected
    function GetEnumerator: IEnumerator<TAgent>;
    function GetNonGenericEnumerator: IEnumerator; override;
  public
    constructor Create(const ACount: Integer);
  end;

function NewFieldAgent(const AIndex: Integer): TAgent;

implementation

uses
  System.SysUtils;

function NewFieldAgent(const AIndex: Integer): TAgent;
begin
  Result := TAgent.Create;
  Result.CodeName := 'Agent ' + AIndex.ToString;
  Result.RealName := 'Operative ' + AIndex.ToString;
  Result.PrimarySkill.Name := 'Field';
  Result.PrimarySkill.Level := 1 + (AIndex mod 10);
end;

constructor TAgentRangeEnumerator.Create(const ALast: Integer);
begin
  inherited Create;
  fNext := 1;
  fLast := ALast;
end;

function TAgentRangeEnumerator.GetCurrent: TAgent;
begin
  Result := fCurrent;
end;

function TAgentRangeEnumerator.GetCurrentObject: TObject;
begin
  Result := fCurrent;
end;

function TAgentRangeEnumerator.MoveNext: Boolean;
begin
  Result := fNext <= fLast;
  if Result then
  begin
    fCurrent := NewFieldAgent(fNext);
    Inc(fNext);
  end;
end;

procedure TAgentRangeEnumerator.Reset;
begin
  fNext := 1;
end;

constructor TAgentRange.Create(const ACount: Integer);
begin
  inherited Create;
  fCount := ACount;
end;

function TAgentRange.GetEnumerator: IEnumerator<TAgent>;
begin
  Result := TAgentRangeEnumerator.Create(fCount);
end;

function TAgentRange.GetNonGenericEnumerator: IEnumerator;
begin
  Result := TAgentRangeEnumerator.Create(fCount);
end;

end.
