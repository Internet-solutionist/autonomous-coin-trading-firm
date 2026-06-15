# Helper to run the MetaOrchestrator training example
# Usage: just double-click this file, or from any PowerShell:
#   & "E:\coin-Trading firm-V2.23\run_training.ps1"

$ErrorActionPreference = "Stop"

# Always navigate to the project folder first
Set-Location "E:\coin-Trading firm-V2.23"

Write-Host "Working directory: $(Get-Location)" -ForegroundColor Green

# Force solid local dev (sqlite + mock LLM + in-memory control fallback).
# This matches the no-Docker workflow and prevents "db" hostname or missing-key issues.
$env:COIN_DB_URL = "sqlite:///./coin_local.db"
$env:COIN_LLM_PROVIDER = "mock"
$env:COIN_REDIS_URL = ""
$env:ENVIRONMENT = "development"

Write-Host "Env: DB=sqlite, LLM=mock, REDIS=fallback" -ForegroundColor Yellow

# Run the training script using the project's venv Python
& ".\venv\Scripts\python.exe" "examples\04_run_meta_orchestrator.py"