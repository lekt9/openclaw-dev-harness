#!/usr/bin/env bash
# Collect diagnostic info from the dev environment.
# Usage: ./debug-session.sh [--deep] [--logs <n>]

set -euo pipefail

DEEP=""
LOG_LINES=50

while [[ $# -gt 0 ]]; do
  case "$1" in
    --deep) DEEP="--deep"; shift ;;
    --logs) LOG_LINES="$2"; shift 2 ;;
    *) echo "Unknown: $1"; exit 1 ;;
  esac
done

echo "=== OpenClaw Dev Diagnostics ==="
echo ""

echo "--- Version ---"
openclaw --dev --version 2>/dev/null || echo "(not installed)"
echo ""

echo "--- Status ---"
openclaw --dev status --all 2>/dev/null || echo "(gateway not running)"
echo ""

echo "--- Gateway Health ---"
openclaw --dev health --verbose 2>/dev/null || echo "(gateway not reachable)"
echo ""

echo "--- Plugins ---"
openclaw --dev plugins list 2>/dev/null || echo "(no plugins)"
echo ""

echo "--- Plugin Doctor ---"
openclaw --dev plugins doctor 2>/dev/null || echo "(no issues)"
echo ""

echo "--- Hooks ---"
openclaw --dev hooks list 2>/dev/null || echo "(no hooks)"
echo ""

echo "--- Skills ---"
openclaw --dev skills list 2>/dev/null || echo "(no skills)"
echo ""

echo "--- Sessions ---"
openclaw --dev sessions --verbose 2>/dev/null || echo "(no sessions)"
echo ""

if [ -n "$DEEP" ]; then
  echo "--- Security Audit ---"
  openclaw --dev security audit 2>/dev/null || echo "(audit skipped)"
  echo ""

  echo "--- Doctor (deep) ---"
  openclaw --dev doctor --non-interactive --deep 2>/dev/null || echo "(doctor skipped)"
  echo ""
fi

echo "--- Recent Logs (last ${LOG_LINES} lines) ---"
openclaw --dev logs --limit "${LOG_LINES}" --plain 2>/dev/null || echo "(no logs available)"
echo ""

echo "=== Diagnostics Complete ==="
