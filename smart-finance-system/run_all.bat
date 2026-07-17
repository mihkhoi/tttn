@echo off
title Smart Finance System Launcher
echo ====================================================
echo    STARTING SMART FINANCE SYSTEM - ALL SERVICES
echo ====================================================

echo [1/3] Starting AI Service...
start "AI Service" cmd /k "cd ai_service && .\.venv\Scripts\activate && python -m uvicorn app.main:app --port 5000"

echo [2/3] Starting Backend...
start "Backend Server" cmd /k "cd backend && .\mvnw.cmd spring-boot:run"

echo [3/3] Starting Flutter App...
start "Flutter App" cmd /k "cd mobile_web_app && flutter run"

echo.
echo ====================================================
echo  ALL SERVICES ARE STARTING UP!
echo  - Please wait a few seconds for Backend to boot.
echo  - Check the 3 new windows for logs.
echo ====================================================
pause
