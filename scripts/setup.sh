#!/usr/bin/env bash
# One-time local setup: Python venv + dependencies, Node dependencies, and env files.
# Safe to re-run; it never overwrites an existing .env or .env.local.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_PORT="${API_PORT:-8000}"

say() { printf '\n==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# Submodules (a plain `git clone` leaves them empty)
if [ ! -f "$ROOT/test-taker-backend/main.py" ] || [ ! -f "$ROOT/test-taker-frontend/package.json" ]; then
  say "Fetching git submodules"
  git -C "$ROOT" submodule update --init --recursive || die "could not fetch submodules (clone with --recurse-submodules)"
fi

# Tool checks
command -v python3 >/dev/null || die "python3 not found (need 3.10+)"
python3 - <<'PY' || die "Python 3.10 or newer is required"
import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)
PY
command -v node >/dev/null || die "node not found (need 20.9+)"
command -v npm >/dev/null || die "npm not found"
node -e 'const [a,b]=process.versions.node.split(".").map(Number); process.exit(a>20||(a===20&&b>=9)?0:1)' || die "Node 20.9 or newer is required (found $(node --version))"

say "Backend: virtualenv and dependencies"
cd "$ROOT/test-taker-backend"
[ -d .venv ] || python3 -m venv .venv
.venv/bin/python -m pip install --quiet --upgrade pip
.venv/bin/python -m pip install --quiet -r requirements.txt
if [ ! -f .env ]; then
  cp .env.example .env
  KEY="$(.venv/bin/python -c 'import secrets; print(secrets.token_urlsafe(48))')"
  sed -i.bak "s|^SECRET_KEY=.*|SECRET_KEY=${KEY}|" .env && rm -f .env.bak
  echo "created test-taker-backend/.env with a fresh SECRET_KEY"
fi

say "Frontend: dependencies"
cd "$ROOT/test-taker-frontend"
npm ci --no-audit --no-fund
if [ ! -f .env.local ]; then
  echo "NEXT_PUBLIC_API_BASE_URL=http://localhost:${API_PORT}" > .env.local
  echo "created test-taker-frontend/.env.local"
fi

say "Done"
echo "Start both servers with:  scripts/dev.sh"
echo "Optional (AI questions and essay scoring): install Ollama and pull the models in test-taker-backend/.env"
