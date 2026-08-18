@echo off
setlocal

REM TeamQA Platform - local development startup (Windows).
REM Requires: Node.js 18+, and a reachable Postgres database (local install,
REM or a free cloud Postgres connection string pasted into backend\.env).

set ROOT_DIR=%~dp0
set BACKEND_DIR=%ROOT_DIR%backend
set FRONTEND_DIR=%ROOT_DIR%frontend

echo ============================================================
echo  TeamQA Platform - starting up (local development)
echo ============================================================

cd /d "%BACKEND_DIR%"
if not exist ".env" (
  copy .env.example .env >nul
  echo Created backend\.env from .env.example - edit DATABASE_URL if needed.
)

if not exist node_modules (
  echo [1/4] Installing backend dependencies...
  call npm install
)

echo [2/4] Applying database schema...
call npm run migrate

echo [3/4] Starting backend on http://localhost:8000 ...
start "TeamQA Backend" cmd /k "cd /d "%BACKEND_DIR%" && npm start"

cd /d "%FRONTEND_DIR%"
if not exist node_modules (
  echo [4/4] Installing frontend dependencies...
  call npm install
)

echo Starting frontend on http://localhost:3000 ...
start "TeamQA Frontend" cmd /k "cd /d "%FRONTEND_DIR%" && npm run dev -- --host 0.0.0.0 --port 3000"

timeout /t 5 /nobreak >nul
echo ============================================================
echo  Ready! Frontend: http://localhost:3000   Backend: http://localhost:8000
echo  Two windows were opened - close them to stop the servers.
echo  If the backend window shows a DB error, check DATABASE_URL in backend\.env
echo ============================================================
start http://localhost:3000

endlocal
