@echo off
setlocal EnableDelayedExpansion

:: ============================================================================
:: YOU - Personal AI Financial Twin
:: Production Build Script
:: ============================================================================

set "PROJECT_NAME=YOU - Personal AI Financial Twin"
set "APPS_DESKTOP_DIR=apps\desktop"

:: Colors
set "GREEN=[92m"
set "YELLOW=[93m"
set "RED=[91m"
set "CYAN=[96m"
set "RESET=[0m"

cls
echo.
echo %CYAN%============================================================================%RESET%
echo %CYAN%  %PROJECT_NAME% - Production Build%RESET%
echo %CYAN%============================================================================%RESET%
echo.

:: Check if we're in the right directory
if not exist "%~dp0%APPS_DESKTOP_DIR%" (
    echo %RED%[ERROR] Cannot find '%APPS_DESKTOP_DIR%' directory%RESET%
    echo %YELLOW%    Make sure you're running this from the project root.%RESET%
    pause
    exit /b 1
)

:: Check dependencies
echo %CYAN%[1/4] Checking dependencies...%RESET%

where rustc >nul 2>&1
if %errorlevel% neq 0 (
    echo %RED%[ERROR] Rust is not installed. Run install.bat first.%RESET%
    pause
    exit /b 1
)
for /f "tokens=*" %%v in ('rustc --version 2^>nul') do echo %GREEN%  - %%v%RESET%

where node >nul 2>&1
if %errorlevel% neq 0 (
    echo %RED%[ERROR] Node.js is not installed. Run install.bat first.%RESET%
    pause
    exit /b 1
)
for /f "tokens=*" %%v in ('node --version 2^>nul') do echo %GREEN%  - Node.js %%v%RESET%

where cargo-tauri >nul 2>&1
if %errorlevel% neq 0 (
    echo %RED%[ERROR] Tauri CLI not installed. Run install.bat first.%RESET%
    pause
    exit /b 1
)
echo.

:: Check node_modules
echo %CYAN%[2/4] Checking project dependencies...%RESET%
if not exist "%~dp0%APPS_DESKTOP_DIR%\node_modules" (
    echo %YELLOW%[INFO] node_modules not found. Running npm install...%RESET%
    pushd "%~dp0%APPS_DESKTOP_DIR%"
    call npm install
    popd
)
echo %GREEN%  - Dependencies: OK%RESET%
echo.

:: Build
echo %CYAN%[3/4] Building production release...%RESET%
echo %YELLOW%    This may take several minutes on first build.%RESET%
echo.

pushd "%~dp0%APPS_DESKTOP_DIR%"
call npm run tauri build
set BUILD_RESULT=%errorlevel%
popd

if %BUILD_RESULT% neq 0 (
    echo.
    echo %RED%[ERROR] Build failed with error code %BUILD_RESULT%%RESET%
    pause
    exit /b %BUILD_RESULT%
)

:: Success
echo.
echo %CYAN%[4/4] Build complete!%RESET%
echo.
echo %GREEN%============================================================================%RESET%
echo %GREEN%  Build Successful!%RESET%
echo %GREEN%============================================================================%RESET%
echo.
echo %YELLOW%Output location:%RESET%
echo   %~dp0%APPS_DESKTOP_DIR%\src-tauri\target\release\
echo.
echo %YELLOW%Installer location:%RESET%
echo   %~dp0%APPS_DESKTOP_DIR%\src-tauri\target\release\bundle\
echo.
pause

endlocal
