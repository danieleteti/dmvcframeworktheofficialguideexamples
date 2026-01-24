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

unit Controllers.BaseU;

interface

uses
  MVCFramework,
  MVCFramework.Commons;

type
  TControllerBase = class(TMVCController)
  protected
    procedure OnBeforeAction(AContext: TWebContext; const AActionName: string;
      var AHandled: Boolean); override;
    procedure OnAfterAction(AContext: TWebContext; const AActionName: string); override;
  end;

implementation

uses
  System.SysUtils,
  Data.DB,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  MVCFramework.ActiveRecord;

{ TControllerBase }

procedure TControllerBase.OnBeforeAction(AContext: TWebContext; const AActionName: string;
  var AHandled: Boolean);
var
  lConn: TFDConnection;
begin
  inherited;
  lConn := TFDConnection.Create(nil);
  lConn.ConnectionDefName := 'municipal_library';
  ActiveRecordConnectionsRegistry.AddDefaultConnection(lConn, True);
end;

procedure TControllerBase.OnAfterAction(AContext: TWebContext; const AActionName: string);
begin
  ActiveRecordConnectionsRegistry.RemoveDefaultConnection;
  inherited;
end;

end.
