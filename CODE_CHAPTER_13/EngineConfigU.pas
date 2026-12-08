// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit EngineConfigU;

interface

uses
  MVCFramework;

procedure ConfigureEngine(AEngine: TMVCEngine);

implementation

uses
  System.SysUtils,
  System.Generics.Collections,
  JsonDataObjects,
  MVCFramework.Commons,
  MVCFramework.DotEnv,
  MVCFramework.Logger,
  MVCFramework.Filters.OIDC,
  MVCFramework.OIDC.JWKS,
  Controllers.HomeU;

function ClaimOf(const AIDToken, AUserInfo: TJsonObject;
  const AName: string): string;
begin
  Result := '';
  if (AIDToken <> nil) and AIDToken.Contains(AName) then
    Result := AIDToken.S[AName]
  else if (AUserInfo <> nil) and AUserInfo.Contains(AName) then
    Result := AUserInfo.S[AName];
end;

procedure ConfigureEngine(AEngine: TMVCEngine);
var
  lOIDC: TMVCOIDCOptions;
begin
  AEngine.AddController(THomeController);

  lOIDC := TMVCOIDCOptions.Default;
  lOIDC.Issuer := dotEnv.Env('oidc.issuer',
    'http://localhost:8180/realms/municipal');
  lOIDC.ClientId := dotEnv.Env('oidc.client_id', 'library-app');
  lOIDC.ClientSecret := dotEnv.Env('oidc.client_secret', 'library-app-secret');
  lOIDC.RedirectUri := dotEnv.Env('oidc.redirect_uri',
    'http://localhost:8112/auth/callback');
  lOIDC.JWTSecret := dotEnv.Env('oidc.session_secret',
    'change-this-session-secret-in-production');
  lOIDC.BaseURL := dotEnv.Env('app.base_url', 'http://localhost:8112');
  lOIDC.Cookie.Secure := dotEnv.Env('oidc.cookie_secure', False);

  lOIDC.OnUserAuthenticated :=
    procedure(const Ctx: TWebContext; const IDToken, UserInfo: TJsonObject;
      const Roles: TList<string>; const Session: TDictionary<string, string>)
    var
      lRealmAccess: TJsonObject;
      lDisplayName: string;
      I: Integer;
    begin
      Session.AddOrSetValue('sub', ClaimOf(IDToken, UserInfo, 'sub'));
      lDisplayName := ClaimOf(IDToken, UserInfo, 'preferred_username');
      if lDisplayName.IsEmpty then
        lDisplayName := ClaimOf(IDToken, UserInfo, 'email');
      if lDisplayName.IsEmpty then
        lDisplayName := ClaimOf(IDToken, UserInfo, 'sub');
      Session.AddOrSetValue('user_id', lDisplayName);
      Session.AddOrSetValue('email', ClaimOf(IDToken, UserInfo, 'email'));
      Session.AddOrSetValue('name', ClaimOf(IDToken, UserInfo, 'name'));

      if (IDToken <> nil) and (IDToken.Types['realm_access'] = jdtObject) then
      begin
        lRealmAccess := IDToken.O['realm_access'];
        if lRealmAccess.Types['roles'] = jdtArray then
          for I := 0 to lRealmAccess.A['roles'].Count - 1 do
            Roles.Add(lRealmAccess.A['roles'].S[I]);
      end;
      if Roles.Count = 0 then
        Roles.Add('member');

      LogI('OIDC sign-in: ' + ClaimOf(IDToken, UserInfo, 'preferred_username') +
        ' roles=[' + string.Join(',', Roles.ToArray) + ']');
    end;

  lOIDC.OnAuthRequired :=
    procedure(const Ctx: TWebContext; const Controller, Action: string;
      var AuthRequired: Boolean)
    begin
      AuthRequired := not Action.StartsWith('Public');
    end;

  lOIDC.ConnectTimeoutMS := dotEnv.Env('oidc.connect_timeout_ms', 3000);
  lOIDC.ReadTimeoutMS := dotEnv.Env('oidc.read_timeout_ms', 5000);

  lOIDC.OnProviderError :=
    procedure(const AContext: TWebContext; const AError: Exception;
      var AHandled: Boolean)
    begin
      AContext.Response.StatusCode := HTTP_STATUS.ServiceUnavailable;
      AContext.Response.SetCustomHeader('Retry-After', '30');
      AContext.Response.ContentType := TMVCMediaType.TEXT_HTML;
      AContext.Response.Content :=
        '<h1>Sign-in is temporarily unavailable</h1>' +
        '<p>The library sign-in service is not answering. ' +
        'Please try again in a minute.</p>';
      AHandled := True;
    end;

  lOIDC.JWKSProvider := TMVCJWKSClient.CreateFromIssuer(lOIDC.Issuer)
    .SetTimeouts(lOIDC.ConnectTimeoutMS, lOIDC.ReadTimeoutMS);

  AEngine.Use(OIDCAuthenticationBundle(lOIDC));
end;

end.
