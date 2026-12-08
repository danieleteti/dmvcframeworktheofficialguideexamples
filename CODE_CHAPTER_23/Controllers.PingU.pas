// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.PingU;

interface

uses
  MVCFramework, MVCFramework.Commons,
  MVCFramework.Serializer.Commons;

type
  TPingResponse = record
    Status: String;
    Engine: String;
    Version: String;
  end;

  TRequestEcho = record
    Method: String;
    PathInfo: String;
    RawPathInfo: String;
    Value: String;
    Q: String;
  end;

  TCookieEcho = record
    Received: String;
  end;

  TTick = class
  private
    fN: Integer;
  public
    constructor Create(const AN: Integer);
    property N: Integer read fN write fN;
  end;

  [MVCPath('/api')]
  TPingController = class(TMVCController)
  public
    [MVCPath('/ping')]
    [MVCHTTPMethod([httpGET, httpHEAD])]
    function Ping: TPingResponse;

    [MVCPath('/echo/($Value)')]
    [MVCHTTPMethod([httpGET, httpPOST, httpPUT, httpPATCH, httpDELETE, httpQUERY])]
    function Echo(const Value: String): TRequestEcho;

    [MVCPath('/cookie')]
    [MVCHTTPMethod([httpGET])]
    function Cookie: TCookieEcho;

    [MVCPath('/ticks')]
    [MVCHTTPMethod([httpGET, httpHEAD])]
    function Ticks: TMVCStreamedResponse;
  end;

implementation

uses
  System.SysUtils, Web.HTTPApp, IdGlobal, MVCFramework.Logger;

constructor TTick.Create(const AN: Integer);
begin
  inherited Create;
  fN := AN;
end;

function TPingController.Ping: TPingResponse;
begin
  Result.Status := 'ok';
  Result.Engine := Config[TMVCConfigKey.ServerName];
  Result.Version := DMVCFRAMEWORK_VERSION;
end;

function TPingController.Echo(const Value: String): TRequestEcho;
begin
  Result.Method := Context.Request.HTTPMethodAsString;
  Result.PathInfo := Context.Request.PathInfo;
  Result.RawPathInfo := Context.Request.RawPathInfo;
  Result.Value := Value;
  Result.Q := Context.Request.QueryStringParam('q');
end;

function TPingController.Cookie: TCookieEcho;
var
  lCookie: TCookie;
begin
  Result.Received := Context.Request.Cookie('greeting');
  lCookie := Context.Response.Cookies.Add;
  lCookie.Name := 'greeting';
  lCookie.Value := 'ciao Bruce; 100%';
  lCookie.Path := '/';
  lCookie.Expires := Now + 1;
  Context.Response.SetCustomHeader('X-Greeting-Expires',
    LocalDateTimeToHttpStr(lCookie.Expires));
end;

function TPingController.Ticks: TMVCStreamedResponse;
begin
  Result := StreamEach<TTick>(
    procedure(const AYield: TMVCYield<TTick>)
    var
      I: Integer;
    begin
      for I := 1 to 5 do
      begin
        LogI('ticks: producing item ' + I.ToString);
        if not AYield(TTick.Create(I)) then
          Exit;
      end;
    end);
end;

end.
