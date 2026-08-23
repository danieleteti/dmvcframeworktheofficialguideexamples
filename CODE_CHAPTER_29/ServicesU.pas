// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit ServicesU;

// A trivial service exposed through an interface. The Minimal API resolves
// any INTERFACE handler parameter from the DI container, so declaring an
// IStatsService argument is all it takes to have one injected.

interface

type
  IStatsService = interface
    ['{B6E1F0C2-7A4D-4E91-9C33-2F8A1D6B5C40}']
    function TotalBooks: Integer;
  end;

  TStatsService = class(TInterfacedObject, IStatsService)
  public
    function TotalBooks: Integer;
  end;

implementation

uses
  MVCFramework.ActiveRecord,
  EntitiesU;

function TStatsService.TotalBooks: Integer;
begin
  // Runs inside the request, so the ActiveRecord connection opened by the
  // group's filter is available here.
  Result := TMVCActiveRecord.Count<TBook>();
end;

end.
