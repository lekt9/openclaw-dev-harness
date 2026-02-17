#!/usr/bin/env bash
# Open TUI connected to the dev gateway.
# Usage: ./dev-tui.sh [--port <port>] [--session <key>] [--deliver]

set -euo pipefail

PORT=19001
SESSION="dev"
DELIVER=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --port) PORT="$2"; shift 2 ;;
    --session) SESSION="$2"; shift 2 ;;
    --deliver) DELIVER="--deliver"; shift ;;
    *) echo "Unknown: $1"; exit 1 ;;
  esac
done

echo "Connecting TUI to dev gateway (port ${PORT}, session: ${SESSION})..."
openclaw --dev tui --session "${SESSION}" ${DELIVER}
