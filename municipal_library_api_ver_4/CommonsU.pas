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

unit CommonsU;

interface

uses
  MVCFramework.Commons;

type
  EMLException = class(EMVCException)

  end;

  TSysConst = class sealed
  public
    const
    PAGE_SIZE = 5;
  const
    PASSWORD_HASHING_ITERATION_COUNT = 100000;
  const
    PASSWORD_KEY_SIZE = 40;
  end;

const
  JWT_SECRET = '978a6sdb6&67"08sd7fb987sdf?2398797q3';

implementation

end.
