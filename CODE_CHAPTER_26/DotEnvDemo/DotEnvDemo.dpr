program DotEnvDemo;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  MVCFramework.DotEnv;

begin
  try
    var lDotEnv := NewDotEnv
      .UseStrategy(TMVCDotEnvPriority.OnlyFile)
      .Build;

    Writeln('=== Plain keys ===');
    Writeln('APP_NAME    = ', lDotEnv.Env('APP_NAME'));
    Writeln('SERVER_PORT = ', lDotEnv.Env('SERVER_PORT', 8080));

    Writeln;
    Writeln('=== Typed reads with defaults ===');
    Writeln('FEATURE_X enabled? ',
      BoolToStr(lDotEnv.Env('FEATURE_X', False), True));
    Writeln('MISSING_KEY with default 42 = ',
      lDotEnv.Env('MISSING_KEY', 42));

    Writeln;
    Writeln('=== Expressions: ${...} placeholders ===');
    Writeln('CONNECTION_STRING = ', lDotEnv.Env('CONNECTION_STRING'));

    Writeln;
    Writeln('=== Built-in variables ===');
    Writeln('GREETING = ', lDotEnv.Env('GREETING'));

    Writeln;
    Writeln('=== Expressions: $[...] evaluated at load time ===');
    Writeln('DB_POOL_SIZE    = ', lDotEnv.Env('DB_POOL_SIZE', 0));
    Writeln('TIMEOUT_SECONDS = ', lDotEnv.Env('TIMEOUT_SECONDS'));
    Writeln('DB_DSN          = ', lDotEnv.Env('DB_DSN'));
    Writeln('ADMIN_URL       = ', lDotEnv.Env('ADMIN_URL'));
    Writeln('BRANCH_AS_TEXT  = ', lDotEnv.Env('BRANCH_AS_TEXT'));
    Writeln('NEXT_BRANCH     = ', lDotEnv.Env('NEXT_BRANCH'));

    Writeln;
    Writeln('Done.');
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
