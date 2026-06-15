# ============================================================
# CoIn - Local Development Starter (SQLite + No Docker)
# ============================================================
# This script is designed for fast local development on Windows
# without needing Docker, Postgres, or Redis.
#
# What it does:
#   - Navigates to the project folder
#   - Uses SQLite database (coin_local.db)
#   - Starts the FastAPI backend on port 8000
#   - Starts Streamlit on port 8501
#
# Usage:
#   1. First time: copy .env.local.example → .env
#   2. Run this script:
#        .\start_local_dev.ps1
#
# To stop everything, use: .\stop_phase3_servers.ps1
# ============================================================

$ErrorActionPreference = "Stop"

Write-Host "`n=== CoIn Local Development Mode ===" -ForegroundColor Cyan
Write-Host "Using SQLite (no Docker required)`n" -ForegroundColor Green

# 1. Navigate to the repository (as you requested)
Set-Location "E:\coin-Trading firm-V2.23"
Write-Host "Working directory: $(Get-Location)`n"

# 2. Force local dev environment (SQLite DB, in-memory Redis fallback, mock LLM)
# This is the SOLID no-Docker workaround. We override everything to avoid "db" or "redis" hostnames.
$env:ENVIRONMENT = "development"
$env:COIN_DB_URL = "sqlite:///./coin_local.db"
$env:COIN_REDIS_URL = ""   # force in-memory fallback in ControlService
$env:COIN_LLM_PROVIDER = "mock"

# Also ensure .env is set for any subprocesses or Pydantic reloads
$envContent = @"
ENVIRONMENT=development
COIN_DB_URL=sqlite:///./coin_local.db
COIN_REDIS_URL=
COIN_LLM_PROVIDER=mock
COIN_EXEC_BROKER=paper
COIN_EXEC_ENABLE_LIVE_TRADING=false
"@
Set-Content -Path ".env" -Value $envContent -Force
Write-Host "Forced local SQLite + mock LLM environment (no Docker dependencies)."
Write-Host "  COIN_DB_URL = $env:COIN_DB_URL"
Write-Host "  COIN_REDIS_URL = (empty → in-memory fallback for controls)"
Write-Host "  COIN_LLM_PROVIDER = mock (no API keys needed)`n"

# 3. Make sure dependencies are installed
if (-not (Test-Path ".\venv\Scripts\python.exe")) {
    Write-Host "Virtual environment not found. Creating one..." -ForegroundColor Yellow
    py -3.12 -m venv venv   # Try 3.12 first, change to 3.13 if needed
    .\venv\Scripts\python.exe -m pip install --upgrade pip
    .\venv\Scripts\python.exe -m pip install -r requirements.txt
}

# 4. Start the API in a new window
Write-Host "Starting FastAPI backend on http://localhost:8000 ..." -ForegroundColor Yellow
Start-Process powershell `
    -ArgumentList "-NoExit", "-Command", "& '.\venv\Scripts\python.exe' -m uvicorn api.main:app --reload --port 8000" `
    -WorkingDirectory (Get-Location) `
    -WindowStyle Normal

# 5. Start Streamlit in another new window
Write-Host "Starting Streamlit on http://localhost:8501 ..." -ForegroundColor Yellow
Start-Process powershell `
    -ArgumentList "-NoExit", "-Command", "& '.\venv\Scripts\python.exe' -m streamlit run streamlit_app.py --server.port 8501" `
    -WorkingDirectory (Get-Location) `
    -WindowStyle Normal

Write-Host "`n✅ Local development servers are starting!" -ForegroundColor Green
Write-Host "Dashboard: http://localhost:8501" -ForegroundColor Cyan
Write-Host "API Docs:  http://localhost:8000/docs`n" -ForegroundColor Cyan

Write-Host "=== Next Steps for Training / Council Cycles ===" -ForegroundColor Yellow
Write-Host "Open a new PowerShell window and run:" -ForegroundColor Gray
Write-Host "  cd `"E:\coin-Trading firm-V2.23`"" -ForegroundColor White
Write-Host "  .\venv\Scripts\python.exe examples\04_run_meta_orchestrator.py" -ForegroundColor White
Write-Host ""
Write-Host "This will run real MetaOrchestrator council cycles and generate decisions/trades" -ForegroundColor Gray
Write-Host "that will appear in the Phase 3 Dashboard." -ForegroundColor Gray
Write-Host ""
Write-Host "Tip: Use .\stop_phase3_servers.ps1 when you're done." -ForegroundColor Gray