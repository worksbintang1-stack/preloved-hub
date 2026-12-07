@echo off
echo ========================================
echo   PRELOVED HUB - Backend Server
echo ========================================
echo.

REM Check if node is installed
where node >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Node.js tidak terinstall!
    echo Silakan install dari: https://nodejs.org/
    pause
    exit /b 1
)

REM Check if node_modules exists
if not exist "node_modules\" (
    echo [INFO] Dependencies belum terinstall
    echo [INFO] Menjalankan npm install...
    call npm install
    if %errorlevel% neq 0 (
        echo [ERROR] npm install gagal!
        pause
        exit /b 1
    )
)

REM Check if .env exists
if not exist ".env" (
    echo [WARNING] File .env tidak ditemukan
    echo [INFO] Menyalin dari .env.example...
    copy .env.example .env
)

echo [INFO] Starting backend server...
echo.
call npm start
