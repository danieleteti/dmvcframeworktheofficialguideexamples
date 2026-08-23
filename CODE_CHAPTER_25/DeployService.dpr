// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

program DeployService;

uses
  Vcl.SvcMgr,
  DeployServiceU in 'DeployServiceU.pas' {DeployService: TService},
  Controllers.HomeU in 'Controllers.HomeU.pas',
  Controllers.HealthU in 'Controllers.HealthU.pas',
  Controllers.PeopleU in 'Controllers.PeopleU.pas',
  EntitiesU in 'EntitiesU.pas',
  ServicesU in 'ServicesU.pas',
  BootConfigU in 'BootConfigU.pas',
  EngineConfigU in 'EngineConfigU.pas';

{$R *.RES}

begin
  if not Application.DelayInitialize or Application.Installing then
    Application.Initialize;
  Application.CreateForm(TDeployService, DeployServiceInstance);
  Application.Run;
end.
