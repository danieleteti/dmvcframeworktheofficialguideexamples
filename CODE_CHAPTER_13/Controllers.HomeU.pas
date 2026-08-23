// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit Controllers.HomeU;

interface

uses
  System.Generics.Collections,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Serializer.Commons;

type
  // The identity of the signed-in user, as this application sees it after
  // the OIDC handshake. Everything here comes out of the session cookie,
  // never out of a second call to the provider.
  [MVCNameCase(ncCamelCase)]
  TProfile = class
  private
    fSubject: string;
    fUserName: string;
    fEmail: string;
    fFullName: string;
    fRoles: TArray<string>;
    fLoggedSince: TDateTime;
  public
    property Subject: string read fSubject write fSubject;
    property UserName: string read fUserName write fUserName;
    property Email: string read fEmail write fEmail;
    property FullName: string read fFullName write fFullName;
    property Roles: TArray<string> read fRoles write fRoles;
    property LoggedSince: TDateTime read fLoggedSince write fLoggedSince;
  end;

  [MVCPath('/')]
  THomeController = class(TMVCController)
  private
    function CurrentProfile: TProfile;
  public
    // Actions whose name starts with "Public" are exempted from
    // authentication by the callback in EngineConfigU.
    [MVCPath('/')]
    [MVCHTTPMethod([httpGET])]
    function PublicIndex: string;

    // Reached only with a valid session cookie. Without one the middleware
    // answers 302 to /auth/login before this method is ever invoked.
    [MVCPath('/profile')]
    [MVCHTTPMethod([httpGET])]
    function Profile: string;

    // The same identity as JSON, for a client that is not a browser.
    [MVCPath('/api/me')]
    [MVCHTTPMethod([httpGET])]
    function Me: TProfile;
  end;

implementation

uses
  System.SysUtils,
  System.NetEncoding;

function THomeController.CurrentProfile: TProfile;
begin
  Result := TProfile.Create;
  try
    Result.UserName := Context.LoggedUser.UserName;
    Result.Roles := Context.LoggedUser.Roles.ToArray;
    Result.LoggedSince := Context.LoggedUser.LoggedSince;
    // CustomData carries whatever OnUserAuthenticated put in the session
    // dictionary, plus the OIDC subject the middleware stores itself.
    if Assigned(Context.LoggedUser.CustomData) then
    begin
      Context.LoggedUser.CustomData.TryGetValue('sub', Result.fSubject);
      Context.LoggedUser.CustomData.TryGetValue('email', Result.fEmail);
      Context.LoggedUser.CustomData.TryGetValue('name', Result.fFullName);
    end;
  except
    Result.Free;
    raise;
  end;
end;

function THomeController.PublicIndex: string;
begin
  ContentType := TMVCMediaType.TEXT_HTML;
  Result :=
    '<!doctype html><html><head><meta charset="utf-8">' +
    '<title>Municipal Library</title></head><body>' +
    '<h1>Municipal Library</h1>' +
    '<p>This page is public.</p>' +
    '<p><a href="/profile">My profile</a> (requires sign in)</p>' +
    '<p><a href="/auth/login">Sign in</a> | ' +
    '<a href="/auth/logout">Sign out</a></p>' +
    '</body></html>';
end;

function THomeController.Profile: string;
var
  lProfile: TProfile;
begin
  ContentType := TMVCMediaType.TEXT_HTML;
  lProfile := ToFree<TProfile>(CurrentProfile);
  Result :=
    '<!doctype html><html><head><meta charset="utf-8">' +
    '<title>Profile</title></head><body>' +
    '<h1>Signed in</h1>' +
    '<ul>' +
    '<li>subject: ' + THTMLEncoding.HTML.Encode(lProfile.Subject) + '</li>' +
    '<li>username: ' + THTMLEncoding.HTML.Encode(lProfile.UserName) + '</li>' +
    '<li>email: ' + THTMLEncoding.HTML.Encode(lProfile.Email) + '</li>' +
    '<li>name: ' + THTMLEncoding.HTML.Encode(lProfile.FullName) + '</li>' +
    '<li>roles: ' + THTMLEncoding.HTML.Encode(string.Join(', ', lProfile.Roles)) + '</li>' +
    '</ul>' +
    '<p><a href="/auth/logout">Sign out</a></p>' +
    '</body></html>';
end;

function THomeController.Me: TProfile;
begin
  Result := CurrentProfile;
end;

end.
