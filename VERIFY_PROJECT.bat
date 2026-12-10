@echo off
setlocal
cd /d "%~dp0"
where flutter >nul 2>&1
if errorlevel 1 goto fail
call flutter pub get
if errorlevel 1 goto fail
call dart run build_runner build --delete-conflicting-outputs
if errorlevel 1 goto fail
call dart format lib test
if errorlevel 1 goto fail
call flutter analyze
if errorlevel 1 goto fail
call flutter test
if errorlevel 1 goto fail
echo All verification commands succeeded.
pause
exit /b 0
:fail
echo Verification stopped. Copy the first error above.
pause
exit /b 1
