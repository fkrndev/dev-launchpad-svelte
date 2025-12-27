@echo off
setlocal enabledelayedexpansion

echo ========================================
echo   Laravel Project Creator
echo   Laravel + Inertia + Svelte + Sanctum
echo ========================================
echo.

REM Check if PowerShell is available
where powershell >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo PowerShell tidak ditemukan!
    echo Script ini memerlukan PowerShell untuk berjalan.
    pause
    exit /b 1
)

REM Run PowerShell script
powershell -ExecutionPolicy Bypass -File "%~dp0create-project.ps1"

pause
