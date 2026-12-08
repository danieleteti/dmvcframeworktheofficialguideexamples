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
  [MVCPath('/api/secure')]
  TSecureController = class(TMVCController)
  public
    [MVCPath('/profile')]
    [MVCHTTPMethod([httpGET])]
    function GetProfile: TMVCStringDictionary;

    [MVCPath('/admin')]
    [MVCHTTPMethod([httpGET])]
    function GetAdminArea: TMVCStringDictionary;

    [MVCPath('/csrf-token')]
    [MVCHTTPMethod([httpGET])]
    function GetCSRFToken: TMVCStringDictionary;

    [MVCPath('/notes')]
    [MVCHTTPMethod([httpPOST])]
    function CreateNote: IMVCResponse;
  end;

implementation

uses
  System.SysUtils,
  MVCFramework.Filters,
  AuthenticationU;

function TSecureController.GetProfile: TMVCStringDictionary;
begin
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

function TSecureController.GetCSRFToken: TMVCStringDictionary;
begin
  Result := StrDict(['csrf_token'],
    [CSRFToken(CSRFSecret, CSRFSessionId(Context))]);
end;

function TSecureController.CreateNote: IMVCResponse;
begin
  Result := CreatedResponse('', 'Note saved for ' +
    Context.LoggedUser.UserName);
end;

end.
