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

unit Controllers.MyControllerU;

interface

uses
  MVCFramework, MVCFramework.Commons, MVCFramework.Serializer.Commons;

type

  [MVCPath('/api')]
  TMyController = class(TMVCController) 
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    procedure Index;

    [MVCPath('/reversedstrings/($Value)')]
    [MVCHTTPMethod([httpGET])]
    procedure GetReversedString(const Value: String);
  end;

implementation

uses
  System.SysUtils, MVCFramework.Logger, System.StrUtils;

procedure TMyController.Index;
begin
  //use Context property to access to the HTTP request and response 
  Render('Hello DelphiMVCFramework World');
end;

procedure TMyController.GetReversedString(const Value: String);
begin
  Render(System.StrUtils.ReverseString(Value.Trim));
end;




end.
