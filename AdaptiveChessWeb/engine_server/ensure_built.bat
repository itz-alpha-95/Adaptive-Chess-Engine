@echo off
rem ===========================================================================
rem  Builds engine_server.exe when it is missing, or when any C++ file in src\
rem  is newer than it (for example after you change LEARNING_SPEED in
rem  src\LearningSystem.h). Used by start.bat, train.bat, match.bat, test.bat, reset.bat.
rem ===========================================================================
cd /d "%~dp0"
if not exist "engine_server.exe" goto :build
if not exist "BUILD_4.3.2.stamp" goto :build
where powershell >nul 2>nul
if errorlevel 1 exit /b 0
powershell -NoProfile -ExecutionPolicy Bypass -Command "$exe = (Get-Item engine_server.exe).LastWriteTime; if (Get-ChildItem src -File | Where-Object { $_.LastWriteTime -gt $exe }) { exit 1 } else { exit 0 }" >nul 2>nul
if not errorlevel 1 exit /b 0
echo [INFO] The C++ code changed since the last build: recompiling the engine...

:build
call "%~dp0build.bat"
cd /d "%~dp0"
if not exist "BUILD_4.3.2.stamp" exit /b 1
if not exist "engine_server.exe" exit /b 1
exit /b 0
