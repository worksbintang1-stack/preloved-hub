@echo off
echo ========================================
echo   PRELOVED HUB - Complete Setup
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

REM Check if MySQL is running
echo [INFO] Checking MySQL service...
sc query MySQL | find "RUNNING" >nul
if %errorlevel% neq 0 (
    echo [WARNING] MySQL service tidak berjalan
    echo [INFO] Mencoba start MySQL service...
    net start MySQL
    if %errorlevel% neq 0 (
        echo [ERROR] Gagal start MySQL!
        echo Silakan start MySQL service secara manual
        pause
        exit /b 1
    )
)
echo [OK] MySQL service running

REM Check if .env exists
if not exist ".env" (
    echo [INFO] Menyalin .env.example ke .env...
    copy .env.example .env
)

REM Install dependencies
echo.
echo [INFO] Installing dependencies...
call npm install
if %errorlevel% neq 0 (
    echo [ERROR] npm install gagal!
    pause
    exit /b 1
)

REM Setup database
echo.
echo [INFO] Setting up database...
call npm run setup-db
if %errorlevel% neq 0 (
    echo [ERROR] Database setup gagal!
    echo.
    echo Troubleshooting:
    echo 1. Pastikan MySQL berjalan
    echo 2. Cek username/password di file .env
    echo 3. Jalankan manual: mysql -u root -p ^< database/schema.sql
    pause
    exit /b 1
)

echo.
echo ========================================
echo   Setup Completed Successfully!
echo ========================================
echo.
echo Next steps:
echo   1. Run: start-backend.bat
echo   2. Backend akan berjalan di http://localhost:3000
echo   3. Jalankan Flutter frontend
echo.
pause
