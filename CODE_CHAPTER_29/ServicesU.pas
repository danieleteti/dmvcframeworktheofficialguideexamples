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
  Result := TMVCActiveRecord.Count<TBook>();
end;

end.
