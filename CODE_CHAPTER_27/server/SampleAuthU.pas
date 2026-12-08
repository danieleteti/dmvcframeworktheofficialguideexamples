// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit SampleAuthU;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  MVCFramework,
  MVCFramework.Commons;

type
  TSampleAuth = class(TInterfacedObject, IMVCAuthenticationHandler)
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

procedure TSampleAuth.OnRequest(
  const AContext: TWebContext;
  const ControllerQualifiedClassName: string;
  const ActionName: string;
  var AuthenticationRequired: Boolean);
begin
  AuthenticationRequired := SameText(ActionName, 'GetSecret');
end;

procedure TSampleAuth.OnAuthentication(
  const AContext: TWebContext;
  const UserName: string;
  const Password: string;
  UserRoles: TList<string>;
  var IsValid: Boolean;
  const SessionData: TSessionData);
begin
  IsValid := (not UserName.IsEmpty) and UserName.Equals(Password);
  if IsValid then
    UserRoles.Add('user');
end;

procedure TSampleAuth.OnAuthorization(
  const AContext: TWebContext;
  UserRoles: TList<string>;
  const ControllerQualifiedClassName: string;
  const ActionName: string;
  var IsAuthorized: Boolean);
begin
  IsAuthorized := True;
end;

end.
