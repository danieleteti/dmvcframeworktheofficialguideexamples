// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit RefreshTokenU;

interface

uses
  MVCFramework.JWT.RefreshToken;

var
  gRefreshStore: IMVCRefreshTokenStore;

implementation

initialization

gRefreshStore := TMVCInMemoryRefreshTokenStore.Create;

finalization

gRefreshStore := nil;

end.
