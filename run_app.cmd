@echo off
REM Run the Flutter app with config from root .env
REM Usage: run_app.cmd [extra flutter run args]
REM Example: run_app.cmd -d chrome
REM          run_app.cmd

cd /d "%~dp0smart_home_app-feature-report_account_integration"

REM Route device traffic for backend port 3000 back to this PC over USB.
adb reverse tcp:3000 tcp:3000 >nul 2>&1

REM Flutter-only runtime config. Keep root .env unchanged for ESP32/other builds.
set "FLUTTER_DEFINES=%TEMP%\bongdenv2_flutter_defines.env"
(
	echo SERVER_IP=127.0.0.1
	echo BACKEND_PORT=3000
) > "%FLUTTER_DEFINES%"

flutter run --dart-define-from-file="%FLUTTER_DEFINES%" %*
