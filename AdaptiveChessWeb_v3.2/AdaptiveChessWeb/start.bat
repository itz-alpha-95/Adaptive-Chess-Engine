@echo off
echo ========================================================
echo   Starting Self-Learning Engine (Adaptive C++ Chess Engine)
echo ========================================================

cd /d "%~dp0"

rem An engine left running from before would keep port 8642 (and block a rebuild): close it
taskkill /f /im engine_server.exe >nul 2>nul

rem Compile the engine the first time, and again whenever its C++ code changed (e.g. LEARNING_SPEED)
call "%~dp0engine_server\ensure_built.bat"
if errorlevel 1 goto :build_failed
cd /d "%~dp0"

:launch
echo [INFO] Launching C++ Engine on port 8642...
start "Self-Learning Engine C++ Server" /min /d "%~dp0engine_server" "%~dp0engine_server\engine_server.exe"

rem Wait until the engine answers (up to 20 s), then open the game from the engine itself
where curl >nul 2>nul
if errorlevel 1 goto :no_curl
set /a tries=0
:wait_engine
rem (it must be our engine answering: another program could also use the port)
curl -s -m 2 http://127.0.0.1:8642/state 2>nul | findstr /c:"presets" >nul
if not errorlevel 1 goto :open_app
set /a tries+=1
if %tries% geq 20 goto :engine_not_answering
timeout /t 1 /nobreak >nul
goto :wait_engine

:no_curl
timeout /t 3 /nobreak >nul

:open_app
echo [INFO] Opening the game at http://localhost:8642/ ...
start "" "http://localhost:8642/"
echo.
echo Self-Learning Engine is running!
echo   Game:   http://localhost:8642/   (you can bookmark it)
echo   Keep the minimised "Self-Learning Engine C++ Server" window open while you play.
echo.
pause
exit /b 0

:engine_not_answering
echo.
echo [WARNING] The engine did not answer on http://localhost:8642 .
echo           Open the "Self-Learning Engine C++ Server" window to see why
echo           (for example "Bind failed": another program is using port 8642).
echo           Opening the game with the browser engine instead...
start "" "%~dp0index.html"
pause
exit /b 1

:build_failed
echo.
echo [ERROR] engine_server.exe could not be built. See the errors above.
pause
exit /b 1
