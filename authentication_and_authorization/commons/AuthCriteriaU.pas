{******************************************************************************}
{                                                                              }
{  DMVCFramework - The Official Guide                                          }
{  Code Examples                                                               }
{                                                                              }
{  Copyright (c) 2020 Daniele Teti                                             }
{  https://www.danieleteti.it                                                  }
{                                                                              }
{  Licensed for use by purchasers of "DMVCFramework - The Official Guide"      }
{  book. You may use this code in your own projects, both personal and         }
{  commercial. Redistribution of the source code, modified or unmodified,      }
{  is not permitted without written permission from the author.                }
{                                                                              }
{  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.             }
{                                                                              }
{  Book: https://leanpub.com/delphimvcframework                                }
{  Patreon: https://www.patreon.com/c/delphimvcframework                       }
{                                                                              }
{******************************************************************************}

unit AuthCriteriaU;

interface

uses
  MVCFramework, System.Generics.Collections;

type
  TAuthCriteria = class(TInterfacedObject, IMVCAuthenticationHandler)
  public
    procedure OnRequest(const AContext: TWebContext;
      const AControllerQualifiedClassName: string; const AActionName: string;
      var AAuthenticationRequired: Boolean);
    procedure OnAuthentication(const AContext: TWebContext;
      const AUserName: string; const APassword: string;
      AUserRoles: TList<String>;
      var AIsValid: Boolean;
      const ASessionData: TDictionary<string, string>);
    procedure OnAuthorization(const AContext: TWebContext;
      AUserRoles: TList<string>;
      const AControllerQualifiedClassName: string; const AActionName: string;
      var AIsAuthorized: Boolean);
  end;

implementation

uses
  System.SysUtils, PrivateControllerU;

{ TAuthCriteria }

procedure TAuthCriteria.OnAuthentication(const AContext: TWebContext;
  const AUserName, APassword: string; AUserRoles: TList<string>;
  var AIsValid: Boolean;
  const ASessionData: TDictionary<String, String>);
begin
  AIsValid := APassword = ('pwd' + AUserName);
  if not AIsValid then
  begin
    Exit;
  end;
  if AUserName = 'user1' then
  begin
    AUserRoles.Add('role1');
  end
  else if AUserName = 'user2' then
  begin
    AUserRoles.Add('role2');
  end
  else if AUserName = 'user3' then
  begin
    AUserRoles.Add('role1');
    AUserRoles.Add('role2');
  end;
  AIsValid := AUserRoles.Count > 0;
end;

procedure TAuthCriteria.OnAuthorization(const AContext: TWebContext;
  AUserRoles: System.Generics.Collections.TList<String>;
  const AControllerQualifiedClassName, AActionName: string;
  var AIsAuthorized: Boolean);
begin
  AIsAuthorized := False;
  if AUserRoles.Contains('role1') then
  begin
    AIsAuthorized := AIsAuthorized or (AActionName = 'ActionForRole1');
  end;
  if AUserRoles.Contains('role2') then
  begin
    AIsAuthorized := AIsAuthorized or (AActionName = 'ActionForRole2');
  end;
end;

procedure TAuthCriteria.OnRequest(const AContext: TWebContext;
  const AControllerQualifiedClassName, AActionName: string;
  var AAuthenticationRequired: Boolean);
begin
  AAuthenticationRequired := AControllerQualifiedClassName = TPrivateController.QualifiedClassName;
end;

end.
