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

type
  TCustomer = class
  private
    fID: Integer;
    fName: String;
    fCity: String;
  public
    property ID: Integer read fID write fID;
    property Name: String read fName write fName;
    property City: String read fCity write fCity;
    constructor Create(ID: Integer; Name, City: String);
  end;

  // A small DTO that exposes the Singleton clock state.
  TClockInfo = class
  private
    fStartedAt: TDateTime;
    fServerTime: TDateTime;
    fUptime: String;
  public
    property StartedAt: TDateTime read fStartedAt write fStartedAt;
    property ServerTime: TDateTime read fServerTime
      write fServerTime;
    property Uptime: String read fUptime write fUptime;
  end;

implementation

constructor TCustomer.Create(ID: Integer; Name, City: String);
begin
  inherited Create;
  fID := ID;
  fName := Name;
  fCity := City;
end;

end.
