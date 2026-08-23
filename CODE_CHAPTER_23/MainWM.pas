// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************
//
// The classic WebBroker WebModule model. This is the ONLY place MainWM
// appears in the book. A TWebModule hosts a TMVCEngine created with the
// engine.Create(Self, AConfigAction) overload (engine owned by the module).
//
// In 3.5.0 you normally do NOT hand-write this unit: TMVCServerFactory.
// CreateWebBroker builds an equivalent module for you. MainWM is kept here
// to show exactly what WebBroker plugs the engine into.

unit MainWM;

interface

uses
  System.SysUtils, System.Classes,
  Web.HTTPApp,
  MVCFramework;

type
  TMainWebModule = class(TWebModule)
    procedure WebModuleCreate(Sender: TObject);
    procedure WebModuleDestroy(Sender: TObject);
  private
    FEngine: TMVCEngine;
  end;

var
  WebModuleClass: TComponentClass = TMainWebModule;

implementation

uses
  MVCFramework.Commons,
  EngineConfigU;

{$R *.dfm}

procedure TMainWebModule.WebModuleCreate(Sender: TObject);
begin
  FEngine := TMVCEngine.Create(Self,
    procedure(Config: TMVCConfig)
    begin
      Config[TMVCConfigKey.ServerName] := 'WebBroker';
    end);
  ConfigureEngine(FEngine);
end;

procedure TMainWebModule.WebModuleDestroy(Sender: TObject);
begin
  FEngine.Free;
end;

end.
