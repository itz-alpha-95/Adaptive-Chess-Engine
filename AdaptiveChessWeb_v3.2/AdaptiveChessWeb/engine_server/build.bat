@echo off
setlocal
echo ========================================================
echo   Compiling Self-Learning Engine C++ (v4.3.2)
echo ========================================================

cd /d "%~dp0"
set "PATH=C:\msys64\ucrt64\bin;%PATH%"

where g++ >nul 2>nul
if errorlevel 1 goto :no_compiler

if exist BUILD_4.3.2.stamp del BUILD_4.3.2.stamp

echo Using compiler: g++
g++ -std=c++17 -O3 -static -static-libgcc -static-libstdc++ -I./src -o engine_server.exe src/main.cpp src/ChessRules.cpp src/Evaluator.cpp src/ChessEngine.cpp src/LearningSystem.cpp src/HttpServer.cpp src/Arena.cpp src/Coach.cpp -lws2_32 -lpthread
if errorlevel 1 goto :build_failed
if not exist engine_server.exe goto :build_failed

echo built> BUILD_4.3.2.stamp
echo.
echo [SUCCESS] Built engine_server.exe
echo   Server:     start.bat  (or engine_server.exe)
echo   Self test:  test.bat   (engine_server.exe --perft)
echo   Training:   train.bat  (engine_server.exe --train 30 --opp club)
echo   Proof:      match.bat  (engine_server.exe --match 48: new beginner vs learned bot)
endlocal
exit /b 0

:no_compiler
echo [ERROR] g++ compiler not found in PATH or C:\msys64\ucrt64\bin!
echo         Install MSYS2 (https://www.msys2.org) and run: pacman -S mingw-w64-ucrt-x86_64-gcc
endlocal
exit /b 1

:build_failed
echo.
echo [ERROR] Build failed. Check the compiler errors above.
echo         If it says "Permission denied", close the "Self-Learning Engine C++ Server" window and try again.
endlocal
exit /b 1
