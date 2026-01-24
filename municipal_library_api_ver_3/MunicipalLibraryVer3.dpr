program MunicipalLibraryVer3;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  MVCFramework,
  MVCFramework.Logger,
  MVCFramework.Commons,
  MVCFramework.Signal,
  Web.ReqMulti,
  Web.WebReq,
  Web.WebBroker,
  IdContext,
  IdHTTPWebBrokerBridge,
  Controllers.CustomersU in 'Controllers.CustomersU.pas',
  MunicipalLibraryWM in 'MunicipalLibraryWM.pas' {MunicipalLibraryWebModule: TWebModule},
  EntitiesU in 'EntitiesU.pas',
  Controllers.BooksU in 'Controllers.BooksU.pas',
  Controllers.BaseU in 'Controllers.BaseU.pas',
  Controllers.LendingsU in 'Controllers.LendingsU.pas',
  CommonsU in 'CommonsU.pas',
  Controllers.UsersU in 'Controllers.UsersU.pas',
  Controllers.AuthorsU in 'Controllers.AuthorsU.pas';

{$R *.res}


procedure RunServer(APort: Integer);
var
  LServer: TIdHTTPWebBrokerBridge;
begin
  LogI('** DMVCFramework Server ** build ' + DMVCFRAMEWORK_VERSION);
  LServer := TIdHTTPWebBrokerBridge.Create(nil);
  try
    LServer.OnParseAuthentication := TMVCParseAuthentication.OnParseAuthentication;
    LServer.DefaultPort := APort;

    { more info about MaxConnections
      http://www.indyproject.org/docsite/html/frames.html?frmname=topic&frmfile=TIdCustomTCPServer_MaxConnections.html }
    LServer.MaxConnections := 0;

    { more info about ListenQueue
      http://www.indyproject.org/docsite/html/frames.html?frmname=topic&frmfile=TIdCustomTCPServer_ListenQueue.html }
    LServer.ListenQueue := 200;
    LServer.Active := True;

    LogI('CTRL+C to shutdown the server');
    WaitForTerminationSignal;
    EnterInShutdownState;
  finally
    LServer.Free;
  end;
end;

begin
  ReportMemoryLeaksOnShutdown := True;
  IsMultiThread := True;
  UseConsoleLogger := True;
  UseLoggerVerbosityLevel := levDebug;
  try
    if WebRequestHandler <> nil then
      WebRequestHandler.WebModuleClass := WebModuleClass;
    WebRequestHandlerProc.MaxConnections := 1024;
    RunServer(8080);
  except
    on E: Exception do
      LogException(E, E.Message);
  end;

end.
