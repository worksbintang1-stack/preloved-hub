# PRELOVED HUB - PowerShell Starter Script
# Run with: .\START_PROJECT.ps1

function Show-Menu {
    Clear-Host
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "    PRELOVED HUB - Quick Start" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "1. Setup Database & Backend (First time)" -ForegroundColor Yellow
    Write-Host "2. Start Backend Only" -ForegroundColor Green
    Write-Host "3. Start Frontend (Flutter)" -ForegroundColor Green
    Write-Host "4. Start Backend & Frontend (Both)" -ForegroundColor Green
    Write-Host "5. Test Backend" -ForegroundColor Magenta
    Write-Host "6. Exit" -ForegroundColor Red
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
}

function Test-Requirements {
    Write-Host "Checking requirements..." -ForegroundColor Yellow
    
    # Check Node.js
    try {
        $nodeVersion = node --version 2>$null
        Write-Host "[OK] Node.js: $nodeVersion" -ForegroundColor Green
    } catch {
        Write-Host "[ERROR] Node.js not found!" -ForegroundColor Red
        Write-Host "Install from: https://nodejs.org/" -ForegroundColor Yellow
        return $false
    }
    
    # Check MySQL
    try {
        $mysqlVersion = mysql --version 2>$null
        Write-Host "[OK] MySQL: $mysqlVersion" -ForegroundColor Green
    } catch {
        Write-Host "[WARNING] MySQL not found in PATH" -ForegroundColor Yellow
        Write-Host "Make sure MySQL is installed and running" -ForegroundColor Yellow
    }
    
    return $true
}

function Setup-Database {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "   Setup Database & Backend" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    Set-Location backend
    
    # Install dependencies
    Write-Host "Installing dependencies..." -ForegroundColor Yellow
    npm install
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] npm install failed!" -ForegroundColor Red
        Set-Location ..
        return
    }
    
    # Setup database
    Write-Host ""
    Write-Host "Setting up database..." -ForegroundColor Yellow
    npm run setup-db
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Database setup failed!" -ForegroundColor Red
        Write-Host ""
        Write-Host "Troubleshooting:" -ForegroundColor Yellow
        Write-Host "1. Pastikan MySQL berjalan: net start MySQL" -ForegroundColor White
        Write-Host "2. Cek username/password di .env" -ForegroundColor White
        Write-Host "3. Coba manual: mysql -u root -p < database/schema.sql" -ForegroundColor White
    } else {
        Write-Host ""
        Write-Host "[SUCCESS] Setup completed!" -ForegroundColor Green
        Write-Host ""
        Write-Host "Next: Start backend & frontend" -ForegroundColor Yellow
    }
    
    Set-Location ..
    Write-Host ""
    Read-Host "Press Enter to continue"
}

function Start-Backend {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "   Starting Backend Server..." -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD\backend'; Write-Host 'Backend Server' -ForegroundColor Green; npm start"
    
    Write-Host "Backend starting in new window..." -ForegroundColor Green
    Start-Sleep -Seconds 2
}

function Start-Frontend {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "   Starting Flutter App..." -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD\frontend_preloved'; Write-Host 'Flutter App' -ForegroundColor Magenta; flutter run"
    
    Write-Host "Frontend starting in new window..." -ForegroundColor Green
    Start-Sleep -Seconds 2
}

function Test-Backend {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "   Testing Backend..." -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/health" -UseBasicParsing
        Write-Host "Status: $($response.StatusCode)" -ForegroundColor Green
        Write-Host "Response:" -ForegroundColor Yellow
        Write-Host $response.Content -ForegroundColor White
    } catch {
        Write-Host "[ERROR] Cannot connect to backend!" -ForegroundColor Red
        Write-Host "Make sure backend is running (Option 2)" -ForegroundColor Yellow
    }
    
    Write-Host ""
    Read-Host "Press Enter to continue"
}

# Main Script
Clear-Host

Write-Host ""
Write-Host "Checking requirements..." -ForegroundColor Yellow
if (-not (Test-Requirements)) {
    Write-Host ""
    Write-Host "Please install missing requirements first!" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit
}

# Main Menu Loop
do {
    Show-Menu
    $choice = Read-Host "Choose option (1-6)"
    
    switch ($choice) {
        "1" {
            Setup-Database
        }
        "2" {
            Start-Backend
        }
        "3" {
            Start-Frontend
        }
        "4" {
            Start-Backend
            Start-Sleep -Seconds 3
            Start-Frontend
        }
        "5" {
            Test-Backend
        }
        "6" {
            Write-Host ""
            Write-Host "Thank you!" -ForegroundColor Cyan
            Write-Host ""
            Start-Sleep -Seconds 1
            exit
        }
        default {
            Write-Host "Invalid option!" -ForegroundColor Red
            Start-Sleep -Seconds 1
        }
    }
} while ($true)
