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

// Wires the OpenID Connect middleware. Every value that identifies the
// provider comes from the environment: an issuer, a client id and a client
// secret are deployment facts, not source code.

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
  MVCFramework.Middleware.OIDC,
  MVCFramework.OIDC.JWKS,
  Controllers.HomeU;

// Reads a claim from the ID token, falling back to the UserInfo document.
// Which of the two carries a given claim depends on how the provider is
// configured, so an application that wants both should ask both.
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
  lIssuer: string;
begin
  AEngine.AddController(THomeController);

  lIssuer := dotEnv.Env('oidc.issuer',
    'http://localhost:8180/realms/municipal');

  AEngine.AddMiddleware(
    UseOIDCAuthentication(
      // Called once per successful sign-in, right after the ID token has
      // been validated. This is where provider claims become application
      // identity: whatever lands in Roles and Session is what the session
      // cookie will carry from here on.
      procedure(const Ctx: TWebContext; const IDToken, UserInfo: TJsonObject;
        const Roles: TList<string>; const Session: TDictionary<string, string>)
      var
        lRealmAccess: TJsonObject;
        lDisplayName: string;
        I: Integer;
      begin
        // The middleware pre-fills user_id with the OIDC subject, and
        // user_id is what becomes Context.LoggedUser.UserName. A subject
        // is a machine identifier, so I keep it under its own key and put
        // something readable in its place.
        Session.AddOrSetValue('sub', ClaimOf(IDToken, UserInfo, 'sub'));
        // Fall back rather than assume: preferred_username is what Keycloak
        // sends, Google does not send it at all, and a blank username is a
        // worse outcome than an email address.
        lDisplayName := ClaimOf(IDToken, UserInfo, 'preferred_username');
        if lDisplayName.IsEmpty then
          lDisplayName := ClaimOf(IDToken, UserInfo, 'email');
        if lDisplayName.IsEmpty then
          lDisplayName := ClaimOf(IDToken, UserInfo, 'sub');
        Session.AddOrSetValue('user_id', lDisplayName);
        Session.AddOrSetValue('email', ClaimOf(IDToken, UserInfo, 'email'));
        Session.AddOrSetValue('name', ClaimOf(IDToken, UserInfo, 'name'));

        // Keycloak puts realm roles under realm_access.roles. Other
        // providers name this differently, or do not send roles at all,
        // which is why role mapping is application code and not a setting.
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
      end,

      // Called before every action. Anything not named Public* needs a
      // session; the middleware redirects to the login URL when there is none.
      procedure(const Ctx: TWebContext; const Controller, Action: string;
        var AuthRequired: Boolean)
      begin
        AuthRequired := not Action.StartsWith('Public');
      end,

      lIssuer,
      dotEnv.Env('oidc.client_id', 'library-app'),
      dotEnv.Env('oidc.client_secret', 'library-app-secret'),
      dotEnv.Env('oidc.redirect_uri',
        'http://localhost:8112/auth/callback'),
      // Signs the local session cookie. Unrelated to the provider's keys.
      dotEnv.Env('oidc.session_secret',
        'change-this-session-secret-in-production'))

    // Needed for the provider-side logout redirect back to this app.
    .SetBaseURL(dotEnv.Env('app.base_url', 'http://localhost:8112'))
    // The demo runs on plain HTTP; a Secure cookie would never be sent.
    // In production this stays True and the app is served over HTTPS.
    .SetCookieSecure(dotEnv.Env('oidc.cookie_secure', False))
    // Verifies the ID token signature against the provider's published
    // keys. Without it the middleware trusts the TLS channel alone.
    .SetJWKSProvider(TMVCJWKSClient.CreateFromIssuer(lIssuer))
  );
end;

end.
