@echo off
cd /d "%~dp0"
call "%~dp0ensure_built.bat"
if errorlevel 1 (echo Build failed: see the errors above. & pause & exit /b 1)
echo This makes the Self-Learning Engine a beginner again (all stats level 1, Elo 400).
echo Close the server window first.
pause
engine_server.exe --reset
pause
