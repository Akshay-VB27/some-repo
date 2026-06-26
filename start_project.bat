@echo off
title Start ContextCraft

echo =======================================================
echo           Starting ContextCraft Services
echo =======================================================
echo.

echo 1) Start everything using Docker (Frontend + Backend + DB)
echo 2) Start ONLY the Frontend natively (npm run dev)
echo.
set /p choice="Enter your choice (1 or 2): "

if "%choice%"=="1" goto docker
if "%choice%"=="2" goto frontend

echo Invalid choice.
pause
exit

:docker
echo.
echo Starting Docker containers...
docker compose up --build
pause
exit

:frontend
echo.
echo Installing frontend dependencies (if missing) and starting Vite...
cd frontend
call npm install
call npm run dev
pause
exit
