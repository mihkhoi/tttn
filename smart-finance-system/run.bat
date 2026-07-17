@echo off
title Smart Finance System Launcher
echo ====================================================
echo    STARTING SMART FINANCE SYSTEM - ALL SERVICES
echo ====================================================

echo [1/3] Starting AI Service...
start "AI Service" cmd /k "cd /d %~dp0ai_service && .\.venv\Scripts\activate && python -m uvicorn app.main:app --port 5000"

echo [2/3] Starting Backend...
start "Backend" cmd /k "cd /d %~dp0backend && .\mvnw.cmd spring-boot:run"

echo [3/3] Starting Flutter App...
echo Please select your device in the new window.
start "Flutter App" cmd /k "cd /d %~dp0mobile_web_app && flutter run"

echo.
echo ====================================================
echo  ALL SERVICES ARE STARTING UP!
echo  - AI Service: port 5000
echo  - Backend: port 8081
echo  - Flutter: Please choose your device in the Flutter window.
echo ====================================================
pause
