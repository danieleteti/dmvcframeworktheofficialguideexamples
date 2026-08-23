// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit SampleSSEControllerU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.SSEController,
  MVCFramework.SSE;

type
  // A minimal Server-Sent Events endpoint. Every interval it pushes a
  // "tick" event carrying an incrementing counter. The SSE client in the
  // demo and the tests subscribe to /api/ticks and receive these events.
  [MVCPath('/api/ticks')]
  TTicksSSEController = class(TMVCSSEController)
  protected
    procedure OnInterval(const AConnection: TSSEConnection;
      var ANextIntervalMS: Integer); override;
    function Interval: Integer; override;
  end;

implementation

uses
  System.SysUtils;

{ TTicksSSEController }

function TTicksSSEController.Interval: Integer;
begin
  Result := 300;
end;

procedure TTicksSSEController.OnInterval(const AConnection: TSSEConnection;
  var ANextIntervalMS: Integer);
var
  LCounter: NativeInt;
begin
  LCounter := NativeInt(AConnection.CustomData) + 1;
  AConnection.CustomData := TObject(LCounter);
  AConnection.Send(
    TSSEMessage.Create('tick', 'tick #' + LCounter.ToString,
      LCounter.ToString));
end;

end.
