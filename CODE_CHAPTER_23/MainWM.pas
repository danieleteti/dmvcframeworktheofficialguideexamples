// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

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
    fEngine: TMVCEngine;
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
  fEngine := TMVCEngine.Create(Self,
    procedure(AConfig: TMVCConfig)
    begin
      AConfig[TMVCConfigKey.ServerName] := 'WebBroker';
    end);
  ConfigureEngine(fEngine);
end;

procedure TMainWebModule.WebModuleDestroy(Sender: TObject);
begin
  fEngine.Free;
end;

end.
