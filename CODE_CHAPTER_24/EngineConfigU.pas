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
  System.IOUtils,
  LoggerPro,
  LoggerPro.Builder,
  LoggerSinksU,
  Controllers.OrdersU,
  Middleware.MetricsU,
  MVCFramework.Commons,
  MVCFramework.DotEnv,
  MVCFramework.Logger,
  MVCFramework.Middleware.Analytics,
  MVCFramework.Middleware.Compression;

function BuildRequestLogWriter: ILogWriter;
var
  lDBFile: string;
begin
  // A dedicated LoggerPro writer for request analytics, pointed at the
  // same SQLite file as the application log. Every request becomes one
  // row, so request history is queryable alongside the application logs.
  lDBFile := TPath.Combine(AppPath,
    dotEnv.Env('logger.db.file', 'logs.db'));
  Result := LoggerProBuilder
    .WriteToAppender(TLoggerProSQLiteAppender.Create(lDBFile))
    .Build;
end;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  // Controllers
  AEngine.AddController(TOrdersController);

  // Metrics first: it answers GET /metrics in OnBeforeRouting and counts
  // every other request in OnAfterRouting.
  AEngine.AddMiddleware(TMVCPrometheusMiddleware.Create('/metrics'));

  // Request logging: the Analytics middleware records one row per request
  // into the SQLite database through its own LoggerPro writer.
  AEngine.AddMiddleware(
    TMVCAnalyticsMiddleware.Create(BuildRequestLogWriter));

  AEngine.AddMiddleware(TMVCCompressionMiddleware.Create);
end;

end.
