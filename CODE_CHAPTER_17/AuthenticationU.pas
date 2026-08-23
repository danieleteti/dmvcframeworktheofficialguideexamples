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
  // JWT authentication handler. Customize OnRequest, OnAuthentication and OnAuthorization
  // to validate credentials against your user store and enforce access rules.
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
  MVCFramework.Logger;

{ TAuthentication }

procedure TAuthentication.OnRequest(
  const AContext: TWebContext;
  const ControllerQualifiedClassName: string;
  const ActionName: string;
  var AuthenticationRequired: Boolean);
begin
  // Borrowing a book requires a valid JWT. Everything else is
  // public. The [MVCRequiresAuthentication] attribute documents
  // the same fact for the Swagger UI.
  AuthenticationRequired := SameText(ActionName, 'BorrowBook');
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
begin
  // TODO: replace with real credential validation (DB, LDAP, …). DO NOT use in production!
  IsValid := (not UserName.IsEmpty) and UserName.Equals(Password);
  if IsValid then
  begin
    LogI(Format('Authentication successful for user: %s', [UserName]));
    // TODO: load actual roles from database
    if UserName = 'admin' then
    begin
      UserRoles.Add('admin');
      UserRoles.Add('user');
    end
    else if UserName = 'manager' then
    begin
      UserRoles.Add('manager');
      UserRoles.Add('user');
    end
    else
    begin
      UserRoles.Add('user');
    end;

    SessionData.AddOrSetValue('user', UserName);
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
  // TODO: implement role-based checks. Default: allow all authenticated users.
  IsAuthorized := True;

  LogI(Format('OnAuthorization: %s.%s for roles [%s] - Authorized: %s',
    [ControllerQualifiedClassName, ActionName,
     String.Join(',', UserRoles.ToArray),
     BoolToStr(IsAuthorized, True)]));
end;

end.
