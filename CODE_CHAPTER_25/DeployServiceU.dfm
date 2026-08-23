object DeployServiceInstance: TDeployService
  AllowPause = False
  DisplayName = 'DMVCFramework Deploy Service'
  OnStart = ServiceStart
  OnStop = ServiceStop
  OnShutdown = ServiceShutdown
  Height = 150
  Width = 215
end
