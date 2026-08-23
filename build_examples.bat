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
    msbuild "%%f" /t:Build /p:Config=Debug /p:Platform=Win32 /v:minimal /nologo > "build_logs\!PROJECT_NAME!.log" 2>&1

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
