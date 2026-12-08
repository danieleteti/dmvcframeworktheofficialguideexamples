// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit DeployServiceU;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.SvcMgr,
  MVCFramework,
  MVCFramework.Server.Intf;

type
  TDeployService = class(TService)
    procedure ServiceStart(Sender: TService; var Started: Boolean);
    procedure ServiceStop(Sender: TService; var Stopped: Boolean);
    procedure ServiceShutdown(Sender: TService);
  private
    fEngine: TMVCEngine;
    fServer: IMVCServer;
    procedure StartEngine;
    procedure StopEngine;
  public
    function GetServiceController: TServiceController; override;
  end;

var
  DeployServiceInstance: TDeployService;

implementation

{$R *.dfm}

uses
  MVCFramework.Commons,
  MVCFramework.DotEnv,
  MVCFramework.Logger,
  MVCFramework.Server.Factory,
  MVCFramework.Container,
  BootConfigU,
  EngineConfigU,
  ServicesU;

procedure ServiceController(CtrlCode: DWord); stdcall;
begin
  DeployServiceInstance.Controller(CtrlCode);
end;

function TDeployService.GetServiceController: TServiceController;
begin
  Result := ServiceController;
end;

procedure TDeployService.StartEngine;
var
  lPort: Integer;
begin
  IsMultiThread := True;
  MVCSerializeNulls := True;
  Boot;

  LogI('** DeployService starting ** build ' +
    DMVCFRAMEWORK_VERSION);

  RegisterServices(DefaultMVCServiceContainer);
  DefaultMVCServiceContainer.Build;

  fEngine := TMVCEngine.Create(
    procedure(AConfig: TMVCConfig)
    begin
      AConfig[TMVCConfigKey.ServerName] :=
        dotEnv.Env('dmvc.server.name', 'DeployService');
      AConfig[TMVCConfigKey.ExposeServerSignature] := 'false';
      AConfig[TMVCConfigKey.ExposeXPoweredBy] := 'false';
    end);
  ConfigureEngine(fEngine);

  fServer := TMVCServerFactory.CreateIndyDirect(fEngine);
  lPort := dotEnv.Env('dmvc.server.port', 8123);
  fServer.Listen(lPort);
  LogI('DeployService listening on port ' + lPort.ToString);
end;

procedure TDeployService.StopEngine;
begin
  if Assigned(fServer) then
  begin
    LogI('DeployService stopping.');
    fServer.Stop;
    fServer := nil;
  end;
  FreeAndNil(fEngine);
  LogI('DeployService stopped.');
end;

procedure TDeployService.ServiceStart(Sender: TService;
  var Started: Boolean);
begin
  try
    StartEngine;
    Started := True;
  except
    on E: Exception do
    begin
      LogF('Start failed: ' + E.Message);
      Started := False;
    end;
  end;
end;

procedure TDeployService.ServiceStop(Sender: TService;
  var Stopped: Boolean);
begin
  StopEngine;
  Stopped := True;
end;

procedure TDeployService.ServiceShutdown(Sender: TService);
begin
  StopEngine;
end;

end.
