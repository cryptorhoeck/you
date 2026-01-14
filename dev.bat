@echo off
setlocal EnableDelayedExpansion

:: ============================================================================
:: YOU - Personal AI Financial Twin
:: Development Server Script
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
echo %CYAN%  %PROJECT_NAME% - Development Mode%RESET%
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
echo %CYAN%[1/3] Checking dependencies...%RESET%

where rustc >nul 2>&1
if %errorlevel% neq 0 (
    echo %RED%[ERROR] Rust is not installed. Run install.bat first.%RESET%
    pause
    exit /b 1
)
echo %GREEN%  - Rust: OK%RESET%

where node >nul 2>&1
if %errorlevel% neq 0 (
    echo %RED%[ERROR] Node.js is not installed. Run install.bat first.%RESET%
    pause
    exit /b 1
)
echo %GREEN%  - Node.js: OK%RESET%

where cargo-tauri >nul 2>&1
if %errorlevel% neq 0 (
    echo %YELLOW%[WARNING] Tauri CLI not found. Installing...%RESET%
    cargo install tauri-cli --locked
)
echo %GREEN%  - Tauri CLI: OK%RESET%
echo.

:: Check node_modules
echo %CYAN%[2/3] Checking project dependencies...%RESET%
if not exist "%~dp0%APPS_DESKTOP_DIR%\node_modules" (
    echo %YELLOW%[INFO] node_modules not found. Running npm install...%RESET%
    pushd "%~dp0%APPS_DESKTOP_DIR%"
    call npm install
    popd
)
echo %GREEN%  - node_modules: OK%RESET%
echo.

:: Start development server
echo %CYAN%[3/3] Starting Tauri development server...%RESET%
echo.
echo %YELLOW%    Hot reload is enabled. Changes will auto-refresh.%RESET%
echo %YELLOW%    Press Ctrl+C to stop the server.%RESET%
echo.
echo %CYAN%============================================================================%RESET%
echo.

pushd "%~dp0%APPS_DESKTOP_DIR%"
call npm run tauri dev
popd

endlocal
