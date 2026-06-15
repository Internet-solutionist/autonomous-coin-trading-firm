# ============================================================
# CoIn Phase 3 - Smart Stop All Servers
# ============================================================
# This improved stop script automatically detects and stops:
#   - Docker Compose services (if running)
#   - Local processes on ports 8000 (API) and 8501 (Streamlit)
#
# Usage (from anywhere):
#   & "E:\coin-Trading firm-V2.23\stop_phase3_servers.ps1"
#
# Or after cd:
#   .\stop_phase3_servers.ps1
# ============================================================

$ErrorActionPreference = "Stop"

Write-Host "`n========================================" -ForegroundColor Red
Write-Host "   CoIn Phase 3 - Stopping All Servers" -ForegroundColor Red
Write-Host "========================================`n" -ForegroundColor Red

# 1. Navigate to the repository folder (as requested)
Write-Host "[1/3] Navigating to repository folder..." -ForegroundColor Yellow
Set-Location "E:\coin-Trading firm-V2.23"
Write-Host "Current location: $(Get-Location)`n" -ForegroundColor Green

# 2. Stop Docker Compose services if they are running
Write-Host "[2/3] Checking for Docker Compose services..." -ForegroundColor Yellow

$dockerStopped = $false
try {
    $services = docker compose ps --format json 2>$null | ConvertFrom-Json -ErrorAction SilentlyContinue

    if ($services) {
        Write-Host "  Docker services detected. Stopping them..." -ForegroundColor Cyan
        
        # Stop all services gracefully
        docker compose stop | Out-Null
        
        # Optional: You can use 'down' instead of 'stop' if you want to remove containers
        # docker compose down | Out-Null
        
        Write-Host "  ✅ Docker Compose services stopped." -ForegroundColor Green
        $dockerStopped = $true
    } else {
        Write-Host "  No running Docker Compose services found." -ForegroundColor Gray
    }
} catch {
    Write-Host "  Could not communicate with Docker (this is normal if not using Docker)." -ForegroundColor Gray
}

# 3. Stop local processes (Python / uvicorn / streamlit) on the known ports
Write-Host "`n[3/3] Stopping any local processes on ports 8000 and 8501..." -ForegroundColor Yellow

function Stop-ProcessOnPort {
    param(
        [Parameter(Mandatory=$true)]
        [int]$Port,
        [string]$ServiceName
    )

    try {
        $connections = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue

        if (-not $connections) {
            Write-Host "  No process found on port $Port ($ServiceName)" -ForegroundColor Gray
            return
        }

        $pids = $connections | Select-Object -ExpandProperty OwningProcess -Unique

        foreach ($procId in $pids) {
            $process = Get-Process -Id $procId -ErrorAction SilentlyContinue

            if ($process) {
                Write-Host "  Stopping $($process.ProcessName) (PID: $procId) on port $Port..." -ForegroundColor Red
                Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
                Start-Sleep -Milliseconds 400
                Write-Host "  ✅ Stopped process on port $Port" -ForegroundColor Green
            }
        }
    }
    catch {
        Write-Host "  Could not query port $Port (may require admin rights)" -ForegroundColor Yellow
    }
}

Stop-ProcessOnPort -Port 8000 -ServiceName "FastAPI / Uvicorn"
Stop-ProcessOnPort -Port 8501 -ServiceName "Streamlit"

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "   All Phase 3 Servers Stopped" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

if ($dockerStopped) {
    Write-Host "Docker services were stopped." -ForegroundColor Gray
}

Write-Host "You can now safely close any remaining PowerShell windows." -ForegroundColor Gray
Write-Host "`nTo start again, use one of these:" -ForegroundColor Gray
Write-Host "  .\start.ps1                  (Recommended - auto detects)" -ForegroundColor Cyan
Write-Host "  .\start_local_dev.ps1        (Force local SQLite mode)" -ForegroundColor Cyan
Write-Host "  .\start_all_phase3.ps1       (Force full Docker mode)`n" -ForegroundColor Cyan