@echo off
setlocal EnableDelayedExpansion

:: ============================================================================
:: YOU - Personal AI Financial Twin
:: Environment Status Check
:: ============================================================================

set "PROJECT_NAME=YOU - Personal AI Financial Twin"

:: Colors
set "GREEN=[92m"
set "YELLOW=[93m"
set "RED=[91m"
set "CYAN=[96m"
set "RESET=[0m"

cls
echo.
echo %CYAN%============================================================================%RESET%
echo %CYAN%  %PROJECT_NAME% - Environment Status%RESET%
echo %CYAN%============================================================================%RESET%
echo.

:: System Info
echo %CYAN%System:%RESET%
for /f "tokens=2 delims==" %%a in ('wmic os get caption /value 2^>nul ^| find "="') do echo   OS: %%a
echo.

:: Rust
echo %CYAN%Rust Toolchain:%RESET%
where rustc >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=*" %%v in ('rustc --version 2^>nul') do echo   %GREEN%[OK]%RESET% %%v
    for /f "tokens=*" %%v in ('cargo --version 2^>nul') do echo   %GREEN%[OK]%RESET% %%v
    where cargo-tauri >nul 2>&1
    if %errorlevel% equ 0 (
        for /f "tokens=*" %%v in ('cargo tauri --version 2^>nul') do echo   %GREEN%[OK]%RESET% tauri-cli %%v
    ) else (
        echo   %RED%[MISSING]%RESET% tauri-cli - run: cargo install tauri-cli --locked
    )
) else (
    echo   %RED%[MISSING]%RESET% Rust - run install.bat
)
echo.

:: Node.js
echo %CYAN%Node.js:%RESET%
where node >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=*" %%v in ('node --version 2^>nul') do echo   %GREEN%[OK]%RESET% Node.js %%v
    for /f "tokens=*" %%v in ('npm --version 2^>nul') do echo   %GREEN%[OK]%RESET% npm %%v
) else (
    echo   %RED%[MISSING]%RESET% Node.js - run install.bat
)
echo.

:: Visual Studio Build Tools
echo %CYAN%Visual Studio Build Tools:%RESET%
set "VS_PATH="
if exist "%ProgramFiles%\Microsoft Visual Studio\2022\BuildTools\VC" set "VS_PATH=%ProgramFiles%\Microsoft Visual Studio\2022\BuildTools"
if exist "%ProgramFiles%\Microsoft Visual Studio\2022\Community\VC" set "VS_PATH=%ProgramFiles%\Microsoft Visual Studio\2022\Community"
if exist "%ProgramFiles%\Microsoft Visual Studio\2022\Professional\VC" set "VS_PATH=%ProgramFiles%\Microsoft Visual Studio\2022\Professional"
if exist "%ProgramFiles%\Microsoft Visual Studio\2022\Enterprise\VC" set "VS_PATH=%ProgramFiles%\Microsoft Visual Studio\2022\Enterprise"
if exist "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools\VC" set "VS_PATH=%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools"

if defined VS_PATH (
    echo   %GREEN%[OK]%RESET% Found at: !VS_PATH!
) else (
    echo   %RED%[MISSING]%RESET% VS Build Tools - run install.bat
)
echo.

:: Project Status
echo %CYAN%Project:%RESET%
if exist "%~dp0apps\desktop\package.json" (
    echo   %GREEN%[OK]%RESET% apps\desktop\package.json found
) else (
    echo   %YELLOW%[WARNING]%RESET% apps\desktop\package.json not found
)

if exist "%~dp0apps\desktop\node_modules" (
    echo   %GREEN%[OK]%RESET% node_modules installed
) else (
    echo   %YELLOW%[PENDING]%RESET% node_modules not installed - run install.bat
)

if exist "%~dp0apps\desktop\src-tauri\Cargo.toml" (
    echo   %GREEN%[OK]%RESET% Tauri backend configured
) else (
    echo   %YELLOW%[WARNING]%RESET% Tauri backend not found
)
echo.

:: Git Status
echo %CYAN%Git:%RESET%
where git >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=*" %%v in ('git --version 2^>nul') do echo   %GREEN%[OK]%RESET% %%v
    pushd "%~dp0" >nul
    for /f "tokens=*" %%b in ('git branch --show-current 2^>nul') do echo   Branch: %%b
    popd >nul
) else (
    echo   %YELLOW%[WARNING]%RESET% Git not installed
)
echo.

echo %CYAN%============================================================================%RESET%
echo.
pause

endlocal
