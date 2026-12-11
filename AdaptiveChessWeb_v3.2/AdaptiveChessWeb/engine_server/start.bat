@echo off
cd /d "%~dp0"
call "%~dp0ensure_built.bat"
if errorlevel 1 goto :failed

:run
echo Starting Self-Learning Engine C++ Backend Server. Open the game at http://localhost:8642/
engine_server.exe
pause
exit /b 0

:failed
echo Compilation failed. Cannot start server.
pause
exit /b 1
