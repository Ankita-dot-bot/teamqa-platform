#!/usr/bin/env bash
# TeamQA Platform - local development startup (Linux/macOS).
# Requires: Node.js 18+, and a reachable Postgres database.
#   - Easiest: install Postgres locally, OR
#   - Use a free cloud Postgres (Neon, Supabase, Render) and paste its
#     connection string into backend/.env as DATABASE_URL.
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"
FRONTEND_DIR="$ROOT_DIR/frontend"

echo "============================================================"
echo " TeamQA Platform - starting up (local development)"
echo "============================================================"

cd "$BACKEND_DIR"
if [ ! -f ".env" ]; then
  cp .env.example .env
  echo "Created backend/.env from .env.example - edit DATABASE_URL if you're not using local Postgres."
fi

if [ ! -d "node_modules" ]; then
  echo "[1/4] Installing backend dependencies..."
  npm install
fi

echo "[2/4] Applying database schema..."
npm run migrate

echo "[3/4] Starting backend (Express) on http://localhost:8000 ..."
nohup npm start > "$ROOT_DIR/backend.log" 2>&1 &
BACKEND_PID=$!

cd "$FRONTEND_DIR"
if [ ! -d "node_modules" ]; then
  echo "[4/4] Installing frontend dependencies..."
  npm install
fi

echo "Starting frontend (Vite) on http://localhost:3000 ..."
nohup npm run dev -- --host 0.0.0.0 --port 3000 > "$ROOT_DIR/frontend.log" 2>&1 &
FRONTEND_PID=$!

cleanup() {
  echo ""
  echo "Stopping servers..."
  kill "$BACKEND_PID" "$FRONTEND_PID" 2>/dev/null || true
  exit 0
}
trap cleanup INT TERM

echo -n "Waiting for backend to become ready"
for i in $(seq 1 30); do
  if curl -s -o /dev/null http://localhost:8000/api/health; then
    echo " done."
    break
  fi
  echo -n "."
  sleep 1
done

echo ""
echo "============================================================"
echo " Ready!"
echo "   Frontend: http://localhost:3000"
echo "   Backend:  http://localhost:8000"
echo "============================================================"
echo " If the backend failed to start, check backend.log - it's almost"
echo " always a Postgres connection issue (DATABASE_URL in backend/.env)."
echo "============================================================"

if command -v xdg-open > /dev/null 2>&1; then
  xdg-open http://localhost:3000 > /dev/null 2>&1 || true
elif command -v open > /dev/null 2>&1; then
  open http://localhost:3000 > /dev/null 2>&1 || true
fi

wait
