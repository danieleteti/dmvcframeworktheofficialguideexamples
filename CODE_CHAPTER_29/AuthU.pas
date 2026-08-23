// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit AuthU;

// A tiny authentication handler for the JWT endpoint filter. The JWT
// filter calls OnAuthentication when a client POSTs credentials to the
// login segment, and fills the roles that RequireRole later checks.
//
// Passwords are in clear text here ON PURPOSE: this chapter is about the
// route surface, not credential storage. Chapter 12 covers PBKDF2 hashing,
// refresh tokens and the rest of the security story.

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  MVCFramework,
  MVCFramework.Commons;

type
  TAppAuthentication = class(TInterfacedObject, IMVCAuthenticationHandler)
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

procedure TAppAuthentication.OnRequest(
  const AContext: TWebContext;
  const ControllerQualifiedClassName: string;
  const ActionName: string;
  var AuthenticationRequired: Boolean);
begin
  // The filter is only attached to the protected groups, so every request
  // that reaches this handler needs a valid identity.
  AuthenticationRequired := True;
end;

procedure TAppAuthentication.OnAuthentication(
  const AContext: TWebContext;
  const UserName: string;
  const Password: string;
  UserRoles: TList<string>;
  var IsValid: Boolean;
  const SessionData: TSessionData);
begin
  // bruce is a librarian (admin), peter is a member (user).
  if (UserName = 'bruce') and (Password = 'banner-secret') then
  begin
    IsValid := True;
    UserRoles.Add('admin');
    UserRoles.Add('user');
  end
  else if (UserName = 'peter') and (Password = 'parker-secret') then
  begin
    IsValid := True;
    UserRoles.Add('user');
  end
  else
    IsValid := False;

  if IsValid then
    LogI('Authentication OK for ' + UserName)
  else
    LogW('Authentication FAILED for ' + UserName);
end;

procedure TAppAuthentication.OnAuthorization(
  const AContext: TWebContext;
  UserRoles: TList<string>;
  const ControllerQualifiedClassName: string;
  const ActionName: string;
  var IsAuthorized: Boolean);
begin
  // Per-route role checks are done by the RequireRole filter, so any
  // authenticated user passes here.
  IsAuthorized := True;
end;

end.
