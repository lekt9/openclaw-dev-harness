#!/usr/bin/env bash
# Start the dev gateway in foreground with verbose logging.
# Usage: ./dev-gateway.sh [--port <port>] [--watch]

set -euo pipefail

PORT=19001
WATCH=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --port) PORT="$2"; shift 2 ;;
    --watch) WATCH=true; shift ;;
    *) echo "Unknown: $1"; exit 1 ;;
  esac
done

if [ "$WATCH" = true ] && command -v pnpm &>/dev/null; then
  echo "Starting gateway in watch mode (port ${PORT})..."
  # If running from source checkout, use pnpm gateway:watch
  # Otherwise fall back to standard gateway
  if [ -f "package.json" ] && grep -q '"gateway:watch"' package.json 2>/dev/null; then
    OPENCLAW_PROFILE=dev pnpm gateway:watch
  else
    openclaw --dev gateway --port "${PORT}" --verbose --force --ws-log full
  fi
else
  echo "Starting dev gateway (port ${PORT})..."
  openclaw --dev gateway --port "${PORT}" --verbose --force --ws-log full
fi
