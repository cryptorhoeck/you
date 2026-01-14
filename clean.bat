@echo off
setlocal EnableDelayedExpansion

:: ============================================================================
:: YOU - Personal AI Financial Twin
:: Clean Build Artifacts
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
echo %CYAN%  %PROJECT_NAME% - Clean Build Artifacts%RESET%
echo %CYAN%============================================================================%RESET%
echo.

:: Parse arguments
set "CLEAN_ALL=0"
if /i "%~1"=="--all" set "CLEAN_ALL=1"
if /i "%~1"=="-a" set "CLEAN_ALL=1"

if "%CLEAN_ALL%"=="1" (
    echo %YELLOW%Full clean mode: Will remove node_modules and Cargo target%RESET%
) else (
    echo %YELLOW%Standard clean: Removing build outputs only%RESET%
    echo %YELLOW%Use 'clean.bat --all' to also remove node_modules%RESET%
)
echo.

echo %YELLOW%Press any key to continue or CTRL+C to cancel...%RESET%
pause > nul
echo.

:: Clean frontend build
echo %CYAN%[1/3] Cleaning frontend build artifacts...%RESET%
if exist "%~dp0%APPS_DESKTOP_DIR%\dist" (
    rmdir /s /q "%~dp0%APPS_DESKTOP_DIR%\dist" 2>nul
    echo %GREEN%  - Removed: dist%RESET%
) else (
    echo   - dist: not found (skipped)
)

if exist "%~dp0%APPS_DESKTOP_DIR%\.next" (
    rmdir /s /q "%~dp0%APPS_DESKTOP_DIR%\.next" 2>nul
    echo %GREEN%  - Removed: .next%RESET%
) else (
    echo   - .next: not found (skipped)
)

if exist "%~dp0%APPS_DESKTOP_DIR%\out" (
    rmdir /s /q "%~dp0%APPS_DESKTOP_DIR%\out" 2>nul
    echo %GREEN%  - Removed: out%RESET%
) else (
    echo   - out: not found (skipped)
)
echo.

:: Clean Rust/Tauri build
echo %CYAN%[2/3] Cleaning Rust/Tauri build artifacts...%RESET%
if exist "%~dp0%APPS_DESKTOP_DIR%\src-tauri\target" (
    if "%CLEAN_ALL%"=="1" (
        rmdir /s /q "%~dp0%APPS_DESKTOP_DIR%\src-tauri\target" 2>nul
        echo %GREEN%  - Removed: src-tauri\target (full)%RESET%
    ) else (
        if exist "%~dp0%APPS_DESKTOP_DIR%\src-tauri\target\release" (
            rmdir /s /q "%~dp0%APPS_DESKTOP_DIR%\src-tauri\target\release" 2>nul
            echo %GREEN%  - Removed: src-tauri\target\release%RESET%
        )
        if exist "%~dp0%APPS_DESKTOP_DIR%\src-tauri\target\debug" (
            rmdir /s /q "%~dp0%APPS_DESKTOP_DIR%\src-tauri\target\debug" 2>nul
            echo %GREEN%  - Removed: src-tauri\target\debug%RESET%
        )
    )
) else (
    echo   - src-tauri\target: not found (skipped)
)
echo.

:: Clean node_modules (only with --all)
echo %CYAN%[3/3] Cleaning node dependencies...%RESET%
if "%CLEAN_ALL%"=="1" (
    if exist "%~dp0%APPS_DESKTOP_DIR%\node_modules" (
        echo %YELLOW%  Removing node_modules (this may take a moment)...%RESET%
        rmdir /s /q "%~dp0%APPS_DESKTOP_DIR%\node_modules" 2>nul
        echo %GREEN%  - Removed: node_modules%RESET%
    ) else (
        echo   - node_modules: not found (skipped)
    )

    :: Also clean package-lock if requested
    if exist "%~dp0%APPS_DESKTOP_DIR%\package-lock.json" (
        del /q "%~dp0%APPS_DESKTOP_DIR%\package-lock.json" 2>nul
        echo %GREEN%  - Removed: package-lock.json%RESET%
    )
) else (
    echo   - node_modules: skipped (use --all to remove)
)
echo.

:: Done
echo %GREEN%============================================================================%RESET%
echo %GREEN%  Clean Complete!%RESET%
echo %GREEN%============================================================================%RESET%
echo.

if "%CLEAN_ALL%"=="1" (
    echo %YELLOW%Run 'install.bat' or 'npm install' in apps\desktop to reinstall dependencies.%RESET%
) else (
    echo %YELLOW%Run 'dev.bat' to start development or 'build.bat' to rebuild.%RESET%
)
echo.
pause

endlocal
