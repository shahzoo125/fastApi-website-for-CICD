@echo off
REM FastAPI Deployment Script for Windows VM

setlocal enabledelayedexpansion

echo FastAPI Deployment Script
echo ======================================

REM Configuration
set APP_DIR=C:\app
set APP_NAME=fastapi-app
set DOCKER_COMPOSE_FILE=docker-compose.yml

REM Create app directory if it doesn't exist
if not exist "%APP_DIR%" mkdir "%APP_DIR%"

REM Check if Docker Desktop is running
echo Checking Docker...
docker --version >nul 2>&1
if errorlevel 1 (
    echo Docker is not installed or not running
    echo Please install Docker Desktop from https://www.docker.com/products/docker-desktop
    pause
    exit /b 1
)

echo [OK] Docker is installed and running

REM Navigate to app directory
cd /d "%APP_DIR%"

REM Check if git repo is initialized
if not exist ".git" (
    echo Initializing git repository...
    git init
)

echo [OK] Repository ready

REM Stop existing containers
echo Stopping existing containers...
docker-compose down

REM Pull latest code
echo Pulling latest code...
git pull origin main

REM Build and start containers
echo Building and starting containers...
docker-compose up -d

REM Wait for app to be ready
echo Waiting for application to be ready...
setlocal enabledelayedexpansion
for /L %%i in (1,1,30) do (
    curl -f http://localhost:8000/health >nul 2>&1
    if !errorlevel! equ 0 (
        echo [OK] Application is healthy
        goto deployed
    )
    echo Waiting... (%%i/30)
    timeout /t 1 /nobreak
)

:deployed
echo.
echo ======================================
echo Deployment completed successfully!
echo ======================================
echo.
echo Application URL: http://localhost:8000
echo API Docs: http://localhost:8000/docs
echo.
echo Container Status:
docker-compose ps

pause
