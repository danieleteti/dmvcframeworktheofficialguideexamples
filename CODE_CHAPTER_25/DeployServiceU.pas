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

// A Windows Service that hosts the very same engine as DeployDemo.dpr.
//
// The difference is the lifecycle. A console server calls RunAndWait, which
// blocks the main thread until a termination signal arrives. A service has no
// blocking main loop: the Service Control Manager drives it through OnStart
// and OnStop. So here we call Listen (start, return immediately) in OnStart
// and Stop in OnStop. The engine is owned by the service and freed last.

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
    FEngine: TMVCEngine;
    FServer: IMVCServer;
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
  LPort: Integer;
begin
  IsMultiThread := True;
  MVCSerializeNulls := True;
  Boot; // dotEnv + logger, before any LogI call

  LogI('** DeployService starting ** build ' +
    DMVCFRAMEWORK_VERSION);

  RegisterServices(DefaultMVCServiceContainer);
  DefaultMVCServiceContainer.Build;

  FEngine := TMVCEngine.Create(
    procedure(Config: TMVCConfig)
    begin
      Config[TMVCConfigKey.ServerName] :=
        dotEnv.Env('dmvc.server.name', 'DeployService');
      Config[TMVCConfigKey.ExposeServerSignature] := 'false';
    end);
  ConfigureEngine(FEngine);

  FServer := TMVCServerFactory.CreateIndyDirect(FEngine);
  LPort := dotEnv.Env('dmvc.server.port', 8123);
  // Listen starts the server and returns at once. Unlike a
  // console host we never call RunAndWait: the SCM owns the
  // lifecycle and would otherwise be blocked.
  FServer.Listen(LPort);
  LogI('DeployService listening on port ' + LPort.ToString);
end;

procedure TDeployService.StopEngine;
begin
  if Assigned(FServer) then
  begin
    LogI('DeployService stopping.');
    FServer.Stop;
    FServer := nil;
  end;
  FreeAndNil(FEngine);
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
