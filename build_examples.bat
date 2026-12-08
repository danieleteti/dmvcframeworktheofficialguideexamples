@echo off
setlocal enabledelayedexpansion

echo ============================================================
echo DMVCFramework Book - Build All Examples
echo ============================================================
echo.

REM Try to find and load Delphi environment if not already loaded
if not defined BDS (
    echo Delphi environment not found, searching...

    REM Try Delphi 13 Florence (37.0)
    if exist "C:\Program Files (x86)\Embarcadero\Studio\37.0\bin\rsvars.bat" (
        echo Found Delphi 13 Florence
        call "C:\Program Files (x86)\Embarcadero\Studio\37.0\bin\rsvars.bat"
        goto :env_found
    )

    REM Try Delphi 12 Athens (23.0)
    if exist "C:\Program Files (x86)\Embarcadero\Studio\23.0\bin\rsvars.bat" (
        echo Found Delphi 12 Athens
        call "C:\Program Files (x86)\Embarcadero\Studio\23.0\bin\rsvars.bat"
        goto :env_found
    )

    REM Try Delphi 11 Alexandria (22.0)
    if exist "C:\Program Files (x86)\Embarcadero\Studio\22.0\bin\rsvars.bat" (
        echo Found Delphi 11 Alexandria
        call "C:\Program Files (x86)\Embarcadero\Studio\22.0\bin\rsvars.bat"
        goto :env_found
    )

    echo ERROR: No Delphi installation found.
    echo Please install Delphi or run this script from RAD Studio Command Prompt.
    pause
    exit /b 1
)

:env_found

echo Using Delphi from: %BDS%
echo.

REM Where the libraries live. Override any of them before calling this script:
REM   set DMVC_HOME=D:\libs\dmvcframework
REM   set TAURUSTLS_HOME=D:\libs\TaurusTLS          (HTTPS, RS256 JWT, OIDC JWKS)
REM   set MCP_SERVER_DELPHI=D:\libs\mcp-server-delphi (chapters 30 and 31)
REM   set SYSTEMONE_DELPHI=D:\libs\systemone-delphi    (Chapter 32)
if not defined DMVC_HOME set DMVC_HOME=C:\DEV\dmvcframework
if not defined TAURUSTLS_HOME set TAURUSTLS_HOME=C:\DLib\TaurusTLS
if not defined MCP_SERVER_DELPHI set MCP_SERVER_DELPHI=C:\DEV\mcp-server-delphi
if not defined SYSTEMONE_DELPHI set SYSTEMONE_DELPHI=C:\DEV\systemone-delphi
REM %%3B is a ";" that msbuild does not split on
set DMVC_PATH=%DMVC_HOME%\sources%%3B%DMVC_HOME%\lib\loggerpro%%3B%DMVC_HOME%\lib\dmustache%%3B%DMVC_HOME%\lib\swagdoc\Source%%3B%DMVC_HOME%\lib\swagdoc\Source\Swag%%3B%TAURUSTLS_HOME%\Source
echo Framework: %DMVC_HOME%
echo.

REM Initialize counters
set TOTAL=0
set SUCCESS=0
set FAILED=0
set FAILED_PROJECTS=

REM Create output directory for logs
if not exist "build_logs" mkdir build_logs

echo Building all .dproj files...
echo.

REM Find and build all .dproj files
for /r %%f in (*.dproj) do (
    set /a TOTAL+=1
    set PROJECT=%%f
    set PROJECT_NAME=%%~nf
    set PROJECT_DIR=%%~dpf

    echo [!TOTAL!] Building: !PROJECT_NAME!
    echo     Path: !PROJECT_DIR!

    REM Build the project using MSBuild
    msbuild "%%f" /t:Build /p:Config=Debug /p:Platform=Win32 /p:DMVC="!DMVC_PATH!" /p:MCP_SERVER_DELPHI="%MCP_SERVER_DELPHI%" /p:SYSTEMONE_DELPHI="%SYSTEMONE_DELPHI%" /v:minimal /nologo > "build_logs\!PROJECT_NAME!.log" 2>&1

    if !ERRORLEVEL! EQU 0 (
        echo     Status: SUCCESS
        set /a SUCCESS+=1
    ) else (
        echo     Status: FAILED - see build_logs\!PROJECT_NAME!.log
        set /a FAILED+=1
        set FAILED_PROJECTS=!FAILED_PROJECTS! !PROJECT_NAME!
    )
    echo.
)

echo ============================================================
echo BUILD SUMMARY
echo ============================================================
echo Total projects:  %TOTAL%
echo Successful:      %SUCCESS%
echo Failed:          %FAILED%
echo.

if %FAILED% GTR 0 (
    echo Failed projects:
    for %%p in (%FAILED_PROJECTS%) do (
        echo   - %%p
    )
    echo.
    echo Check build_logs folder for detailed error messages.
)

echo ============================================================
echo.

if "%1"=="" pause
endlocal
