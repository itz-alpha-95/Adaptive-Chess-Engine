@echo off
cd /d "%~dp0"
call "%~dp0ensure_built.bat"
if errorlevel 1 (echo Build failed: see the errors above. & pause & exit /b 1)
echo ============================================================
echo  Proof of improvement: a brand-new beginner bot (all stats
echo  level 1) against the learned bot, alternating colours over
echo  24 opening lines.
echo ============================================================
set GAMES=%1
if "%GAMES%"=="" set GAMES=48
engine_server.exe --match %GAMES% --a beginner
echo.
echo Per-game results in data\match_results.csv
pause
