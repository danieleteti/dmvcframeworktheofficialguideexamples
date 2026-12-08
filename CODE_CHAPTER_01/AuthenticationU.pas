// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit AuthenticationU;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  MVCFramework,
  MVCFramework.Commons;

type
  TAuthentication = class(TInterfacedObject, IMVCAuthenticationHandler)
  protected
    procedure OnRequest(
      const AContext: TWebContext;
      const ControllerQualifiedClassName: string;
      const ActionName: string;
      var AuthenticationRequired: Boolean);
    procedure OnAuthentication(
      const AContext: TWebContext;
      const UserName: string;
      const Password: string;
      UserRoles: TList<string>;
      var IsValid: Boolean;
      const SessionData: TSessionData);
    procedure OnAuthorization(
      const AContext: TWebContext;
      UserRoles: TList<string>;
      const ControllerQualifiedClassName: string;
      const ActionName: string;
      var IsAuthorized: Boolean);
  end;

implementation

uses
  MVCFramework.DotEnv,
  MVCFramework.Logger;

procedure TAuthentication.OnRequest(
  const AContext: TWebContext;
  const ControllerQualifiedClassName: string;
  const ActionName: string;
  var AuthenticationRequired: Boolean);
begin
  AuthenticationRequired := False;
  LogI(Format('OnRequest: %s.%s - Auth Required: %s',
    [ControllerQualifiedClassName, ActionName, BoolToStr(AuthenticationRequired, True)]));
end;

procedure TAuthentication.OnAuthentication(
  const AContext: TWebContext;
  const UserName: string;
  const Password: string;
  UserRoles: TList<string>;
  var IsValid: Boolean;
  const SessionData: TSessionData);
var
  lExpectedUser, lExpectedPassword: string;
begin
  lExpectedUser := dotEnv.Env('ADMIN_USER');
  lExpectedPassword := dotEnv.Env('ADMIN_PASSWORD');
  if lExpectedUser.IsEmpty or lExpectedPassword.IsEmpty then
  begin
    LogW('Login refused: set ADMIN_USER and ADMIN_PASSWORD in .env, or replace TAuthentication.OnAuthentication with a real user store');
    IsValid := False;
    UserRoles.Clear;
    Exit;
  end;
  IsValid := (UserName = lExpectedUser) and (Password = lExpectedPassword);
  if IsValid then
  begin
    LogI(Format('Authentication successful for user: %s', [UserName]));
    UserRoles.Add('admin');
    UserRoles.Add('user');

    SessionData.AddOrSetValue('login_time', DateTimeToStr(Now));
  end
  else
  begin
    LogW(Format('Authentication failed for user: %s', [UserName]));
    UserRoles.Clear;
  end;
end;

procedure TAuthentication.OnAuthorization(
  const AContext: TWebContext;
  UserRoles: TList<string>;
  const ControllerQualifiedClassName: string;
  const ActionName: string;
  var IsAuthorized: Boolean);
begin
  IsAuthorized := True;

  LogI(Format('OnAuthorization: %s.%s for roles [%s] - Authorized: %s',
    [ControllerQualifiedClassName, ActionName,
     String.Join(',', UserRoles.ToArray),
     BoolToStr(IsAuthorized, True)]));
end;

end.
