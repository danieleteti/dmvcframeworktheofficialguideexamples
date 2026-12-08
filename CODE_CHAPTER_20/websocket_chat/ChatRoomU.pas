// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit ChatRoomU;

interface

uses
  System.SysUtils,
  System.Classes,
  System.SyncObjs,
  System.Generics.Collections;

type
  TChatRoom = class
  private
    FLock: TCriticalSection;
    FHistory: TList<string>;
    FMaxHistory: Integer;
  public
    constructor Create(AMaxHistory: Integer = 50);
    destructor Destroy; override;

    procedure Add(const ALine: string);

    function Snapshot: TArray<string>;
  end;

implementation

constructor TChatRoom.Create(AMaxHistory: Integer);
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FHistory := TList<string>.Create;
  FMaxHistory := AMaxHistory;
end;

destructor TChatRoom.Destroy;
begin
  FHistory.Free;
  FLock.Free;
  inherited;
end;

procedure TChatRoom.Add(const ALine: string);
begin
  FLock.Enter;
  try
    FHistory.Add(ALine);
    while FHistory.Count > FMaxHistory do
      FHistory.Delete(0);
  finally
    FLock.Leave;
  end;
end;

function TChatRoom.Snapshot: TArray<string>;
begin
  FLock.Enter;
  try
    Result := FHistory.ToArray;
  finally
    FLock.Leave;
  end;
end;

end.
