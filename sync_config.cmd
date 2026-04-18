@echo off
setlocal enabledelayedexpansion

REM ============================================
REM sync_config.cmd - Read .env and update all configs
REM   1. main/runtime_config.h  (ESP32 firmware)
REM   2. Print flutter run command with --dart-define
REM ============================================

set "ENV_FILE=%~dp0.env"
if not exist "%ENV_FILE%" (
    echo [ERROR] .env file not found at %ENV_FILE%
    echo         Copy .env.example to .env and edit SERVER_IP
    exit /b 1
)

REM --- Parse .env ---
for /f "usebackq tokens=1,2 delims==" %%A in ("%ENV_FILE%") do (
    set "line=%%A"
    if not "!line:~0,1!"=="#" (
        set "%%A=%%B"
    )
)

if not defined SERVER_IP (
    echo [ERROR] SERVER_IP not found in .env
    exit /b 1
)
if not defined BACKEND_PORT (
    set "BACKEND_PORT=3000"
)

echo.
echo ================================================
echo   Smart Home Config Sync
echo ================================================
echo   SERVER_IP    = %SERVER_IP%
echo   BACKEND_PORT = %BACKEND_PORT%
echo ================================================

REM --- Update runtime_config.h ---
set "CONFIG_H=%~dp0main\runtime_config.h"
if not exist "%CONFIG_H%" (
    echo [WARN] %CONFIG_H% not found, skipping ESP32 config update.
    goto :flutter
)

powershell -ExecutionPolicy Bypass -File "%~dp0scripts\update_config_h.ps1" -ConfigFile "%CONFIG_H%" -ServerIP "%SERVER_IP%" -BackendPort "%BACKEND_PORT%"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to update runtime_config.h
    goto :flutter
)

echo [OK] Updated main/runtime_config.h
echo     CFG_SERVER_IP    = "%SERVER_IP%"
echo     CFG_BACKEND_PORT = "%BACKEND_PORT%"

:flutter
echo.
echo ================================================
echo   Flutter: run with these --dart-define flags:
echo ================================================
echo.
echo   cd smart_home_app-feature-report_account_integration && flutter run --dart-define-from-file=../.env
echo.
echo   Or for release build:
echo   cd smart_home_app-feature-report_account_integration && flutter build apk --dart-define-from-file=../.env
echo.
echo ================================================
echo   Done! Remember to rebuild/flash ESP32 after sync.
echo ================================================

endlocal
