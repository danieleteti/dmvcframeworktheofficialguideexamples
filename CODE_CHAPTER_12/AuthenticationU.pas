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
  // The single point of trust for the whole API. The JWT (and Basic, and
  // cookie) middleware call these three hooks to decide who may call what.
  TAppAuthentication = class(TInterfacedObject,
    IMVCAuthenticationHandler)
  protected
    // Is this action protected, or open to anonymous callers?
    procedure OnRequest(
      const AContext: TWebContext;
      const ControllerQualifiedClassName: string;
      const ActionName: string;
      var AuthenticationRequired: Boolean);
    // Are these credentials valid? If so, fill the user's roles.
    procedure OnAuthentication(
      const AContext: TWebContext;
      const UserName: string;
      const Password: string;
      UserRoles: TList<string>;
      var IsValid: Boolean;
      const SessionData: TSessionData);
    // Given the roles, may this user run this specific action?
    procedure OnAuthorization(
      const AContext: TWebContext;
      UserRoles: TList<string>;
      const ControllerQualifiedClassName: string;
      const ActionName: string;
      var IsAuthorized: Boolean);
  end;

implementation

uses
  MVCFramework.Logger,
  UsersU;

{ TAppAuthentication }

procedure TAppAuthentication.OnRequest(
  const AContext: TWebContext;
  const ControllerQualifiedClassName: string;
  const ActionName: string;
  var AuthenticationRequired: Boolean);
begin
  // Everything under TSecureController needs a valid identity. The Home
  // controller stays public so the reader can hit it without a token.
  AuthenticationRequired :=
    ControllerQualifiedClassName.EndsWith('.TSecureController');
end;

procedure TAppAuthentication.OnAuthentication(
  const AContext: TWebContext;
  const UserName: string;
  const Password: string;
  UserRoles: TList<string>;
  var IsValid: Boolean;
  const SessionData: TSessionData);
var
  lRoles: TArray<string>;
  lRole: string;
begin
  // Delegate to the user store: PBKDF2-verify the password, load roles.
  IsValid := Users.TryAuthenticate(UserName, Password, lRoles);
  if IsValid then
  begin
    for lRole in lRoles do
      UserRoles.Add(lRole);
    // 'username' is reserved by the JWT layer; use a custom claim name.
    SessionData.AddOrSetValue('display_name', UserName);
    LogI('Authentication OK for ' + UserName);
  end
  else
  begin
    UserRoles.Clear;
    LogW('Authentication FAILED for ' + UserName);
  end;
end;

procedure TAppAuthentication.OnAuthorization(
  const AContext: TWebContext;
  UserRoles: TList<string>;
  const ControllerQualifiedClassName: string;
  const ActionName: string;
  var IsAuthorized: Boolean);
begin
  // GetAdminArea is gated behind the 'admin' role. Every other secure
  // action is open to any authenticated user.
  if ActionName = 'GetAdminArea' then
    IsAuthorized := UserRoles.Contains('admin')
  else
    IsAuthorized := True;
end;

end.
