// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.AuthU;

// A tiny protected controller that reports the identity carried by the
// current token. It proves that, past the JWT middleware, the action
// can read the authenticated user's name and roles from the context.

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons;

type
  [MVCNameCase(ncCamelCase)]
  TWhoAmI = class
  private
    fUsername: string;
    fRoles: string;
  public
    property Username: string read fUsername write fUsername;
    property Roles: string read fRoles write fRoles;
  end;

  [MVCPath('/api')]
  TAuthController = class(TMVCController)
  public
    // Returns the username and roles of the current token. The result
    // object is auto-rendered and auto-freed by the framework.
    [MVCPath('/whoami')]
    [MVCHTTPMethod([httpGET])]
    function WhoAmI: TWhoAmI;
  end;

implementation

uses
  System.SysUtils;

function TAuthController.WhoAmI: TWhoAmI;
begin
  Result := TWhoAmI.Create;
  Result.Username := Context.LoggedUser.UserName;
  Result.Roles := string.Join(',', Context.LoggedUser.Roles.ToArray);
end;

end.
