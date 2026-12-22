#!/usr/bin/env bash
# Everything CI would run: backend tests, frontend type-check, lint and production build.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
echo "==> backend tests";  ( cd "$ROOT/test-taker-backend" && .venv/bin/python -m unittest discover -s tests )
echo "==> frontend types"; ( cd "$ROOT/test-taker-frontend" && npx tsc --noEmit )
echo "==> frontend lint";  ( cd "$ROOT/test-taker-frontend" && npx eslint src )
echo "==> frontend build"; ( cd "$ROOT/test-taker-frontend" && npm run build )
echo "All checks passed."
