@echo off
cd /d "%~dp0"
call "%~dp0ensure_built.bat"
if errorlevel 1 (echo Build failed: see the errors above. & pause & exit /b 1)
echo Running move-generation self test (perft)...
engine_server.exe --perft
pause
