// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit AuthHandlerU;

interface

uses
  System.Generics.Collections,
  MVCFramework;

type
  TLibraryAuthHandler = class(TInterfacedObject,
    IMVCAuthenticationHandler)
  public
    procedure OnRequest(const AContext: TWebContext;
      const AControllerQualifiedClassName: string;
      const AActionName: string;
      var AAuthenticationRequired: Boolean);
    procedure OnAuthentication(const AContext: TWebContext;
      const AUserName: string; const APassword: string;
      AUserRoles: TList<string>;
      var AIsValid: Boolean;
      const ASessionData: TDictionary<string, string>);
    procedure OnAuthorization(const AContext: TWebContext;
      AUserRoles: TList<string>;
      const AControllerQualifiedClassName: string;
      const AActionName: string;
      var AIsAuthorized: Boolean);
  end;

implementation

uses
  System.SysUtils,
  MVCFramework.Logger,
  Controllers.HomeU,
  UsersU;

procedure TLibraryAuthHandler.OnRequest(const AContext: TWebContext;
  const AControllerQualifiedClassName, AActionName: string;
  var AAuthenticationRequired: Boolean);
begin
  AAuthenticationRequired :=
    AControllerQualifiedClassName <> THomeController.QualifiedClassName;
end;

procedure TLibraryAuthHandler.OnAuthentication(
  const AContext: TWebContext;
  const AUserName, APassword: string; AUserRoles: TList<string>;
  var AIsValid: Boolean;
  const ASessionData: TDictionary<string, string>);
begin
  AIsValid := AuthenticateUser(AUserName, APassword, AUserRoles);
  if AIsValid then
  begin
    LogI(Format('AUTH login OK for "%s" roles=[%s]',
      [AUserName, string.Join(',', AUserRoles.ToArray)]));
  end
  else
  begin
    LogW(Format('AUTH login FAILED for "%s"', [AUserName]));
  end;
end;

procedure TLibraryAuthHandler.OnAuthorization(
  const AContext: TWebContext; AUserRoles: TList<string>;
  const AControllerQualifiedClassName, AActionName: string;
  var AIsAuthorized: Boolean);
begin
  AIsAuthorized := True;
end;

end.
