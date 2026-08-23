// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.SecureU;

interface

uses
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons;

type
  // Every action here is protected: the auth handler's OnRequest marks
  // TSecureController as requiring a valid identity.
  [MVCPath('/api/secure')]
  TSecureController = class(TMVCController)
  public
    // Any authenticated user. Echoes back who the caller is.
    [MVCPath('/profile')]
    [MVCHTTPMethod([httpGET])]
    function GetProfile: TMVCStringDictionary;

    // Only callers carrying the 'admin' role (enforced in
    // OnAuthorization) reach this action.
    [MVCPath('/admin')]
    [MVCHTTPMethod([httpGET])]
    function GetAdminArea: TMVCStringDictionary;
  end;

implementation

uses
  System.SysUtils;

function TSecureController.GetProfile: TMVCStringDictionary;
begin
  // Context.LoggedUser is populated from the validated token. The
  // returned dictionary is serialized and freed automatically.
  Result := StrDict(
    ['message', 'user', 'roles'],
    ['This is your profile',
     Context.LoggedUser.UserName,
     string.Join(',', Context.LoggedUser.Roles.ToArray)]);
end;

function TSecureController.GetAdminArea: TMVCStringDictionary;
begin
  Result := StrDict(
    ['message', 'user'],
    ['Welcome to the admin area',
     Context.LoggedUser.UserName]);
end;

end.
