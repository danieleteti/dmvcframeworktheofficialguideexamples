program DotEnvDemo;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  MVCFramework.DotEnv;

begin
  try
    // Build the configuration from the ".env" file that sits
    // next to the executable. OnlyFile makes the demo
    // deterministic by ignoring real OS environment variables.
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
    // CONNECTION_STRING is built in the .env file by composing
    // DB_HOST, DB_PORT and DB_NAME via ${...} references.
    Writeln('CONNECTION_STRING = ', lDotEnv.Env('CONNECTION_STRING'));

    Writeln;
    Writeln('=== Built-in variables ===');
    // GREETING uses the built-in ${__dmvc.version__} placeholder.
    Writeln('GREETING = ', lDotEnv.Env('GREETING'));

    Writeln;
    Writeln('Done.');
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
