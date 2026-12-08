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
  HTTPFilters.MetricsU,
  MVCFramework.Commons,
  MVCFramework.DotEnv,
  MVCFramework.Filters;

function BuildRequestLogWriter: ILogWriter;
var
  lDBFile: string;
begin
  lDBFile := TPath.Combine(AppPath,
    dotEnv.Env('logger.db.file', 'logs.db'));
  Result := LoggerProBuilder
    .WriteToAppender(TLoggerProSQLiteAppender.Create(lDBFile))
    .Build;
end;

procedure ConfigureEngine(AEngine: TMVCEngine);
begin
  AEngine.AddController(TOrdersController);

  AEngine.Use(MetricsHTTPFilter('/metrics'));

  AEngine.Use(AnalyticsHTTPFilter(BuildRequestLogWriter));

  if dotEnv.Env('logger.trace.enabled', True) then
    AEngine.Use(TraceHTTPFilter(4096, 'trace'));

  AEngine.Use(CompressionHTTPFilter());
end;

end.
