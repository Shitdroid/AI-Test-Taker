#!/usr/bin/env bash
# Runs the API and the web app together. Ctrl+C stops both.
#   API_PORT (default 8000)   WEB_PORT (default 3000)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_PORT="${API_PORT:-8000}"
WEB_PORT="${WEB_PORT:-3000}"

[ -x "$ROOT/test-taker-backend/.venv/bin/uvicorn" ] && [ -d "$ROOT/test-taker-frontend/node_modules" ] || { echo "Run scripts/setup.sh first." >&2; exit 1; }
for p in "$API_PORT" "$WEB_PORT"; do
  if (exec 3<>"/dev/tcp/127.0.0.1/$p") 2>/dev/null; then echo "Port $p is already in use. Set API_PORT / WEB_PORT to free ports." >&2; exit 1; fi
done

pids=()
cleanup() { trap - INT TERM EXIT; for p in "${pids[@]:-}"; do [ -n "$p" ] && kill "$p" 2>/dev/null || true; done; wait 2>/dev/null || true; }
trap cleanup INT TERM EXIT

( cd "$ROOT/test-taker-backend" && CORS_ORIGINS="${CORS_ORIGINS:-http://localhost:${WEB_PORT},http://127.0.0.1:${WEB_PORT}}" exec .venv/bin/uvicorn main:app --host 127.0.0.1 --port "$API_PORT" ) &
pids+=($!)
( cd "$ROOT/test-taker-frontend" && NEXT_PUBLIC_API_BASE_URL="http://localhost:${API_PORT}" exec npm run dev -- --port "$WEB_PORT" ) &
pids+=($!)

echo "API:  http://localhost:${API_PORT}/docs"
echo "Web:  http://localhost:${WEB_PORT}"
wait -n
