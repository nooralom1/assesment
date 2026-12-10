@echo off
setlocal
cd /d "%~dp0"
where flutter >nul 2>&1
if errorlevel 1 (
  echo Flutter SDK is not on PATH. Install Flutter and reopen this window.
  goto fail
)
call flutter pub get
if errorlevel 1 goto fail
call flutter run
if errorlevel 1 goto fail
exit /b 0
:fail
echo.
echo Launch failed. Copy the error above for troubleshooting.
pause
exit /b 1
