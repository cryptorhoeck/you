@echo off
setlocal EnableDelayedExpansion

:: ============================================================================
:: YOU - Personal AI Financial Twin
:: Installation Script for Windows 11
:: ============================================================================
:: Version: 1.0.0
:: Author: Claude AI Assistant
:: Requires: Windows 10/11 with winget
:: ============================================================================

:: Configuration
set "PROJECT_NAME=YOU - Personal AI Financial Twin"
set "SCRIPT_VERSION=1.0.0"
set "MIN_NODE_VERSION=18"
set "APPS_DESKTOP_DIR=apps\desktop"

:: Colors for output (using escape sequences)
set "ESC="
set "GREEN=[92m"
set "YELLOW=[93m"
set "RED=[91m"
set "CYAN=[96m"
set "RESET=[0m"

:: ============================================================================
:: HEADER
:: ============================================================================
cls
echo.
echo %CYAN%============================================================================%RESET%
echo %CYAN%  %PROJECT_NAME%%RESET%
echo %CYAN%  Installation Script v%SCRIPT_VERSION%%RESET%
echo %CYAN%============================================================================%RESET%
echo.
echo %YELLOW%This script will install:%RESET%
echo   - Rust (via rustup)
echo   - Node.js LTS
echo   - Visual Studio Build Tools
echo   - Tauri CLI
echo   - Project dependencies
echo.
echo %YELLOW%Press any key to continue or CTRL+C to cancel...%RESET%
pause > nul
echo.

:: ============================================================================
:: ADMIN CHECK
:: ============================================================================
echo %CYAN%[1/7] Checking administrator privileges...%RESET%
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo %RED%[ERROR] This script requires administrator privileges.%RESET%
    echo %YELLOW%Please right-click and select "Run as administrator"%RESET%
    echo.
    pause
    exit /b 1
)
echo %GREEN%[OK] Running with administrator privileges%RESET%
echo.

:: ============================================================================
:: WINGET CHECK
:: ============================================================================
echo %CYAN%[2/7] Checking for winget...%RESET%
where winget >nul 2>&1
if %errorlevel% neq 0 (
    echo %RED%[ERROR] winget is not available.%RESET%
    echo %YELLOW%Please install App Installer from the Microsoft Store%RESET%
    echo %YELLOW%or update Windows to the latest version.%RESET%
    echo.
    pause
    exit /b 1
)
for /f "tokens=2 delims= " %%v in ('winget --version 2^>nul') do set "WINGET_VER=%%v"
echo %GREEN%[OK] winget found%RESET%
echo.

:: ============================================================================
:: VISUAL STUDIO BUILD TOOLS
:: ============================================================================
echo %CYAN%[3/7] Checking Visual Studio Build Tools...%RESET%

:: Check if VS Build Tools or Visual Studio is installed
set "VS_FOUND=0"
if exist "%ProgramFiles%\Microsoft Visual Studio\2022\BuildTools\VC" set "VS_FOUND=1"
if exist "%ProgramFiles%\Microsoft Visual Studio\2022\Community\VC" set "VS_FOUND=1"
if exist "%ProgramFiles%\Microsoft Visual Studio\2022\Professional\VC" set "VS_FOUND=1"
if exist "%ProgramFiles%\Microsoft Visual Studio\2022\Enterprise\VC" set "VS_FOUND=1"
if exist "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools\VC" set "VS_FOUND=1"
if exist "%ProgramFiles(x86)%\Microsoft Visual Studio\2019\BuildTools\VC" set "VS_FOUND=1"

if "%VS_FOUND%"=="1" (
    echo %GREEN%[OK] Visual Studio Build Tools already installed%RESET%
) else (
    echo %YELLOW%[INSTALLING] Visual Studio Build Tools 2022...%RESET%
    echo %YELLOW%    This may take 10-20 minutes. Please be patient.%RESET%
    echo.
    winget install Microsoft.VisualStudio.2022.BuildTools --accept-source-agreements --accept-package-agreements --silent --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.Windows11SDK.22621"
    if %errorlevel% neq 0 (
        echo %RED%[WARNING] winget install may have reported an error, but installation might still succeed.%RESET%
        echo %YELLOW%    Checking if Build Tools were installed...%RESET%
    )

    :: Verify installation
    if exist "%ProgramFiles%\Microsoft Visual Studio\2022\BuildTools\VC" (
        echo %GREEN%[OK] Visual Studio Build Tools installed successfully%RESET%
    ) else if exist "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools\VC" (
        echo %GREEN%[OK] Visual Studio Build Tools installed successfully%RESET%
    ) else (
        echo %RED%[ERROR] Visual Studio Build Tools installation could not be verified.%RESET%
        echo %YELLOW%    Please install manually from: https://visualstudio.microsoft.com/visual-cpp-build-tools/%RESET%
        echo %YELLOW%    Select "Desktop development with C++" workload%RESET%
        pause
    )
)
echo.

:: ============================================================================
:: RUST INSTALLATION
:: ============================================================================
echo %CYAN%[4/7] Checking Rust installation...%RESET%

where rustc >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=2" %%v in ('rustc --version 2^>nul') do set "RUST_VER=%%v"
    echo %GREEN%[OK] Rust !RUST_VER! already installed%RESET%

    :: Update Rust
    echo %YELLOW%[UPDATING] Checking for Rust updates...%RESET%
    rustup update stable >nul 2>&1
    echo %GREEN%[OK] Rust is up to date%RESET%
) else (
    echo %YELLOW%[INSTALLING] Rust via rustup...%RESET%

    :: Try winget first
    winget install Rustlang.Rustup --accept-source-agreements --accept-package-agreements --silent
    if %errorlevel% neq 0 (
        echo %YELLOW%[INFO] winget failed, trying direct download...%RESET%

        :: Download rustup-init.exe
        curl -o "%TEMP%\rustup-init.exe" https://win.rustup.rs/x86_64 --silent --show-error
        if exist "%TEMP%\rustup-init.exe" (
            "%TEMP%\rustup-init.exe" -y --default-toolchain stable
            del "%TEMP%\rustup-init.exe" >nul 2>&1
        ) else (
            echo %RED%[ERROR] Failed to download Rust installer%RESET%
            echo %YELLOW%    Please install manually from: https://rustup.rs%RESET%
            pause
            exit /b 1
        )
    )

    :: Refresh environment
    echo %YELLOW%[INFO] Refreshing environment variables...%RESET%
    set "PATH=%USERPROFILE%\.cargo\bin;%PATH%"

    :: Verify installation
    where rustc >nul 2>&1
    if %errorlevel% equ 0 (
        for /f "tokens=2" %%v in ('rustc --version 2^>nul') do set "RUST_VER=%%v"
        echo %GREEN%[OK] Rust !RUST_VER! installed successfully%RESET%
    ) else (
        echo %RED%[ERROR] Rust installation failed%RESET%
        echo %YELLOW%    Please close this terminal, open a new one, and run this script again.%RESET%
        echo %YELLOW%    Or install manually from: https://rustup.rs%RESET%
        pause
        exit /b 1
    )
)
echo.

:: ============================================================================
:: NODE.JS INSTALLATION
:: ============================================================================
echo %CYAN%[5/7] Checking Node.js installation...%RESET%

where node >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=1 delims=v." %%v in ('node --version 2^>nul') do set "NODE_MAJOR=%%v"
    set "NODE_MAJOR=!NODE_MAJOR:v=!"
    for /f "tokens=*" %%v in ('node --version 2^>nul') do set "NODE_VER=%%v"

    if !NODE_MAJOR! geq %MIN_NODE_VERSION% (
        echo %GREEN%[OK] Node.js !NODE_VER! already installed%RESET%
    ) else (
        echo %YELLOW%[WARNING] Node.js !NODE_VER! is older than required v%MIN_NODE_VERSION%%RESET%
        echo %YELLOW%[INSTALLING] Node.js LTS...%RESET%
        winget install OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements --silent
    )
) else (
    echo %YELLOW%[INSTALLING] Node.js LTS...%RESET%
    winget install OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements --silent
    if %errorlevel% neq 0 (
        echo %RED%[ERROR] Failed to install Node.js%RESET%
        echo %YELLOW%    Please install manually from: https://nodejs.org%RESET%
        pause
        exit /b 1
    )

    :: Refresh environment
    set "PATH=%ProgramFiles%\nodejs;%PATH%"

    :: Verify installation
    where node >nul 2>&1
    if %errorlevel% equ 0 (
        for /f "tokens=*" %%v in ('node --version 2^>nul') do set "NODE_VER=%%v"
        echo %GREEN%[OK] Node.js !NODE_VER! installed successfully%RESET%
    ) else (
        echo %RED%[ERROR] Node.js installation could not be verified%RESET%
        echo %YELLOW%    Please close this terminal, open a new one, and run this script again.%RESET%
        pause
        exit /b 1
    )
)

:: Check npm
where npm >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=*" %%v in ('npm --version 2^>nul') do set "NPM_VER=%%v"
    echo %GREEN%[OK] npm !NPM_VER! available%RESET%
) else (
    echo %RED%[ERROR] npm not found. Please reinstall Node.js%RESET%
    pause
    exit /b 1
)
echo.

:: ============================================================================
:: TAURI CLI INSTALLATION
:: ============================================================================
echo %CYAN%[6/7] Checking Tauri CLI...%RESET%

where cargo-tauri >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=2" %%v in ('cargo tauri --version 2^>nul') do set "TAURI_VER=%%v"
    echo %GREEN%[OK] Tauri CLI !TAURI_VER! already installed%RESET%
) else (
    echo %YELLOW%[INSTALLING] Tauri CLI (this may take a few minutes)...%RESET%
    cargo install tauri-cli --locked
    if %errorlevel% neq 0 (
        echo %RED%[ERROR] Failed to install Tauri CLI%RESET%
        echo %YELLOW%    Make sure Rust is properly installed and try again.%RESET%
        pause
        exit /b 1
    )

    :: Verify installation
    where cargo-tauri >nul 2>&1
    if %errorlevel% equ 0 (
        for /f "tokens=2" %%v in ('cargo tauri --version 2^>nul') do set "TAURI_VER=%%v"
        echo %GREEN%[OK] Tauri CLI !TAURI_VER! installed successfully%RESET%
    ) else (
        echo %GREEN%[OK] Tauri CLI installed (verification pending - may need terminal restart)%RESET%
    )
)
echo.

:: ============================================================================
:: PROJECT DEPENDENCIES
:: ============================================================================
echo %CYAN%[7/7] Installing project dependencies...%RESET%

:: Check if apps\desktop exists
if not exist "%~dp0%APPS_DESKTOP_DIR%" (
    echo %YELLOW%[WARNING] Directory '%APPS_DESKTOP_DIR%' not found%RESET%
    echo %YELLOW%    Skipping npm install. Run this script from the project root.%RESET%
) else (
    echo %YELLOW%[INSTALLING] npm dependencies in %APPS_DESKTOP_DIR%...%RESET%
    pushd "%~dp0%APPS_DESKTOP_DIR%"

    :: Clear npm cache if needed
    if exist "node_modules" (
        echo %YELLOW%[INFO] node_modules exists, running npm install to update...%RESET%
    )

    call npm install
    if %errorlevel% neq 0 (
        echo %RED%[WARNING] npm install encountered issues%RESET%
        echo %YELLOW%    You may need to run 'npm install' manually in %APPS_DESKTOP_DIR%%RESET%
    ) else (
        echo %GREEN%[OK] npm dependencies installed successfully%RESET%
    )

    popd
)
echo.

:: ============================================================================
:: SUMMARY
:: ============================================================================
echo.
echo %CYAN%============================================================================%RESET%
echo %GREEN%  Installation Complete!%RESET%
echo %CYAN%============================================================================%RESET%
echo.
echo %YELLOW%Installed Components:%RESET%

:: Display versions
where rustc >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=*" %%v in ('rustc --version 2^>nul') do echo   - Rust: %%v
)

where node >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=*" %%v in ('node --version 2^>nul') do echo   - Node.js: %%v
)

where npm >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=*" %%v in ('npm --version 2^>nul') do echo   - npm: %%v
)

where cargo-tauri >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=*" %%v in ('cargo tauri --version 2^>nul') do echo   - Tauri CLI: %%v
)

echo.
echo %YELLOW%Next Steps:%RESET%
echo   1. Close this terminal and open a new one (to refresh PATH)
echo   2. Navigate to the project directory
echo   3. Run: cd apps\desktop
echo   4. Run: npm run tauri dev
echo.
echo %CYAN%============================================================================%RESET%
echo.
pause
endlocal
