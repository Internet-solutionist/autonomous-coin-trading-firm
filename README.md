# CoIn AI Trading Firm — Autonomous Sovereign Council (Phase 3)

**Status:** Local-first, paper trading only. Full MetaOrchestrator council, control surface (pause + emergency stop), FastAPI, and Streamlit dashboard.

This repo contains the exact code + scripts that were stabilized and tested for reliable local runs on Windows without Docker.

## Root Cause of "Browser connects forever after pressing Refresh"

When you clicked the “🔄 Refresh Feed” button (or any other button), Streamlit re-executes the **entire** `streamlit_app.py` from the top on every interaction.

At the top of every rerun it called:

```python
render_control_panel()
```

`render_control_panel()` immediately did a **synchronous uncached** `requests.get("/api/control/status")`.

This (plus the feed fetch after cache clear) blocked the whole page rerun → UI appeared to "connect forever".

**Fix applied (in this push):**
- Added `@st.cache_data(ttl=3, show_spinner=False)` to `get_control_status()` (same pattern as the decisions feed).
- Clear the cache after Pause/Resume/Emergency actions.
- The decisions feed was already protected (lightweight API default + its own cache + explicit `.clear()` on its button + stripping of heavy `supporting_data`).

After these changes, pressing Refresh Feed should complete quickly.

## Exact Step-by-Step to Run (the commands that worked end-to-end)

```powershell
# 1. cd (once)
cd "E:\coin-Trading firm-V2.23"

# 2. Kill ports (safe)
Get-NetTCPConnection -LocalPort 8000,8501 -State Listen -ErrorAction SilentlyContinue | ForEach-Object { try { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue } catch {} }

# 3. Start servers (opens two new PowerShell windows)
.\start_local_dev.ps1

# Wait for both to say they are running (Uvicorn on 8000, Streamlit on 8501)

# 4. In a NEW window, run the MetaOrchestrator (5 council cycles)
.\run_training.ps1

# 5. Browser - NEW TAB (critical)
# http://localhost:8501

# 6. After training finishes printing, click only the blue "🔄 Refresh Feed" button
# Do NOT spam browser reload while training is running or immediately after.
```

## Stop
```powershell
.\stop_phase3_servers.ps1
```

## Known Environment Note
The current venv may be on Python 3.14 (causes numpy/pandas DLL errors for Streamlit/pandas). If you see DLL errors in the Streamlit window, recreate the venv with Python 3.12 or 3.13.

## Verification
After training you can run:
```powershell
.\venv\Scripts\python.exe scripts/diag_decision_payload.py
```
It will show the lightweight API responses (~3k chars, supporting_data=null by default) that prevent the old browser crash.

## Files in this push
The core runnable pieces + the exact fixes for the refresh hang.

Paper trading only. For learning / demonstration.