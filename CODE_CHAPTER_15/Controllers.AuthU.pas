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
