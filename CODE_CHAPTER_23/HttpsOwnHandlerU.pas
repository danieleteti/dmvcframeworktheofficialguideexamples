// ***************************************************************************
//
// Delphi MVC Framework
//
// Copyright (c) 2010-2026 Daniele Teti and the DMVCFramework Team
//
// https://github.com/danieleteti/delphimvcframework
//
// ***************************************************************************

unit HttpsOwnHandlerU;

interface

uses
  MVCFramework.Server.Intf;

function TLS13IndyConfigurator: TMVCHTTPSConfigurator;

implementation

uses
  System.SysUtils,
  TaurusTLS, TaurusTLSLoader,
  MVCFramework.Server.Indy;

function TLS13IndyConfigurator: TMVCHTTPSConfigurator;
begin
  Result :=
    procedure(AServer: IMVCServer)
    var
      lIndy: TMVCIndyServer;
      lHandler: TTaurusTLSServerIOHandler;
    begin
      if not GetOpenSSLLoader.Load then
        raise Exception.Create('Cannot load OpenSSL 3.x (libcrypto/libssl)');
      lIndy := AServer as TMVCIndyServer;
      lHandler := TTaurusTLSServerIOHandler.Create(lIndy.HTTPServer);
      lHandler.SSLOptions.Mode := sslmServer;
      lHandler.SSLOptions.MinTLSVersion := TLSv1_3;
      lHandler.DefaultCert.PublicKey := AServer.CertFile;
      lHandler.DefaultCert.PrivateKey := AServer.KeyFile;
      lIndy.HTTPServer.IOHandler := lHandler;
    end;
end;

end.
