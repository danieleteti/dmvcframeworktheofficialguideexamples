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
  TAppAuthentication = class(TInterfacedObject,
    IMVCAuthenticationHandler)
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

  TSchemeAuthentication = class(TAppAuthentication,
    IMVCAuthenticationHandler)
  private
    fForBasic: Boolean;
  protected
    procedure OnRequest(
      const AContext: TWebContext;
      const ControllerQualifiedClassName: string;
      const ActionName: string;
      var AuthenticationRequired: Boolean);
  public
    constructor Create(const AForBasic: Boolean);
  end;

function CSRFSecret: string;
function CSRFSessionId(AContext: TWebContext): string;

implementation

uses
  MVCFramework.Logger,
  MVCFramework.DotEnv,
  UsersU;

function CSRFSecret: string;
begin
  Result := dotEnv.Env('csrf.secret',
    'another-secret-for-the-csrf-token-change-it');
end;

function CSRFSessionId(AContext: TWebContext): string;
begin
  Result := AContext.Request.Cookie('jwt_token');
end;

constructor TSchemeAuthentication.Create(const AForBasic: Boolean);
begin
  inherited Create;
  fForBasic := AForBasic;
end;

procedure TSchemeAuthentication.OnRequest(
  const AContext: TWebContext;
  const ControllerQualifiedClassName: string;
  const ActionName: string;
  var AuthenticationRequired: Boolean);
var
  lIsBasic: Boolean;
begin
  inherited OnRequest(AContext, ControllerQualifiedClassName,
    ActionName, AuthenticationRequired);
  lIsBasic := AContext.Request.Headers['Authorization']
    .StartsWith('Basic ', True);
  if lIsBasic <> fForBasic then
    AuthenticationRequired := False;
end;

procedure TAppAuthentication.OnRequest(
  const AContext: TWebContext;
  const ControllerQualifiedClassName: string;
  const ActionName: string;
  var AuthenticationRequired: Boolean);
begin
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
  IsValid := Users.TryAuthenticate(UserName, Password, lRoles);
  if IsValid then
  begin
    for lRole in lRoles do
      UserRoles.Add(lRole);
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
  if ActionName = 'GetAdminArea' then
    IsAuthorized := UserRoles.Contains('admin')
  else
    IsAuthorized := True;
end;

end.
