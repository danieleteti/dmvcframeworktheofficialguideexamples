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

// The authentication handler the JWT middleware calls. It answers
// three questions: is this resource protected (OnRequest), are these
// credentials valid (OnAuthentication), and is this authenticated
// user allowed here (OnAuthorization). Fine-grained "librarian only"
// checks live inside the actions, so OnAuthorization stays permissive:
// any authenticated user passes, and the actions do the rest.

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

{ TLibraryAuthHandler }

procedure TLibraryAuthHandler.OnRequest(const AContext: TWebContext;
  const AControllerQualifiedClassName, AActionName: string;
  var AAuthenticationRequired: Boolean);
begin
  // The public landing page stays open. Everything else under the
  // API requires a valid token.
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
  // Audit the attempt. We log who tried and the outcome, never the
  // password and never the issued token.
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
  // Any authenticated user may reach the protected controllers.
  // The librarian-only rule is enforced inside the actions.
  AIsAuthorized := True;
end;

end.
