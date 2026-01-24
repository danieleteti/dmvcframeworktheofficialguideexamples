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

unit PrivateControllerU;

interface

uses
  MVCFramework, MVCFramework.Commons, MVCFramework.Serializer.Commons;

type

  [MVCPath('/api/private')]
  TPrivateController = class(TMVCController)
  public
    [MVCPath('/role1')]
    [MVCHTTPMethod([httpGET])]
    procedure ActionForRole1;

    [MVCPath('/role2')]
    [MVCHTTPMethod([httpGET])]
    procedure ActionForRole2;
  end;

implementation

uses
  System.SysUtils, MVCFramework.Logger, System.StrUtils;

{ TPrivateController }

procedure TPrivateController.ActionForRole1;
begin
  ContentType := TMVCMediaType.TEXT_PLAIN;
  Render('Response from ActionForRole1');
end;

procedure TPrivateController.ActionForRole2;
begin
  ContentType := TMVCMediaType.TEXT_PLAIN;
  Render('Response from ActionForRole2');
end;

end.
