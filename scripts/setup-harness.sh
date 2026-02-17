#!/usr/bin/env bash
# OpenClaw Dev Harness Setup
# Sets up an isolated --dev environment for extension development and debugging.
# Uses TUI as the primary interaction surface.
#
# Usage: ./setup-harness.sh [--reset] [--auth-choice <choice>] [--port <port>]
#
# Options:
#   --reset         Wipe existing dev state before setup
#   --auth-choice   Auth provider (default: skip). See `openclaw onboard --help`
#   --port          Gateway port (default: 19001)

set -euo pipefail

RESET=false
AUTH_CHOICE="skip"
PORT=19001

while [[ $# -gt 0 ]]; do
  case "$1" in
    --reset) RESET=true; shift ;;
    --auth-choice) AUTH_CHOICE="$2"; shift 2 ;;
    --port) PORT="$2"; shift 2 ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

DEV_HOME="${HOME}/.openclaw-dev"

echo "=== OpenClaw Dev Harness Setup ==="
echo "Dev home: ${DEV_HOME}"
echo "Gateway port: ${PORT}"
echo "Auth: ${AUTH_CHOICE}"
echo ""

# 1. Check openclaw is installed
if ! command -v openclaw &>/dev/null; then
  echo "ERROR: 'openclaw' not found in PATH."
  echo "Install: curl -fsSL https://openclaw.ai/install.sh | bash"
  exit 1
fi

echo "OpenClaw version: $(openclaw --version 2>/dev/null || echo 'unknown')"

# 2. Optional reset
if [ "$RESET" = true ]; then
  echo ""
  echo "Resetting dev environment..."
  openclaw --dev reset --scope full --yes --non-interactive 2>/dev/null || true
  echo "Dev state reset."
fi

# 3. Create dev workspace
DEV_WORKSPACE="${DEV_HOME}/workspace"
mkdir -p "${DEV_WORKSPACE}"
mkdir -p "${DEV_WORKSPACE}/extensions"
mkdir -p "${DEV_WORKSPACE}/hooks"
mkdir -p "${DEV_WORKSPACE}/skills"

# 4. Create extensions scaffold if empty
if [ ! -f "${DEV_WORKSPACE}/extensions/.gitkeep" ]; then
  touch "${DEV_WORKSPACE}/extensions/.gitkeep"
  echo "Created extensions directory at ${DEV_WORKSPACE}/extensions/"
fi

# 5. Run onboard in dev mode (non-interactive)
echo ""
echo "Running dev onboard..."
openclaw --dev onboard \
  --non-interactive \
  --mode local \
  --flow quickstart \
  --auth-choice "${AUTH_CHOICE}" \
  --gateway-port "${PORT}" \
  --skip-channels \
  --skip-skills \
  --skip-health \
  --skip-ui \
  --no-install-daemon \
  --workspace "${DEV_WORKSPACE}" 2>&1 || true

# 6. Enable plugins + verbose logging for dev
echo ""
echo "Applying dev config overrides..."
openclaw --dev config set "plugins.enabled" true 2>/dev/null || true
openclaw --dev config set "plugins.load.paths" "[\"${DEV_WORKSPACE}/extensions\"]" 2>/dev/null || true
openclaw --dev config set "commands.debug" true 2>/dev/null || true

# 7. Run doctor
echo ""
echo "Running doctor check..."
openclaw --dev doctor --non-interactive 2>&1 || true

echo ""
echo "=== Dev Harness Ready ==="
echo ""
echo "Start gateway:  openclaw --dev gateway --port ${PORT} --verbose --force"
echo "Open TUI:       openclaw --dev tui"
echo "View logs:      openclaw --dev logs --follow"
echo "Plugin list:    openclaw --dev plugins list"
echo "Plugin doctor:  openclaw --dev plugins doctor"
echo ""
echo "Extension dir:  ${DEV_WORKSPACE}/extensions/"
echo "Hooks dir:      ${DEV_WORKSPACE}/hooks/"
echo "Skills dir:     ${DEV_WORKSPACE}/skills/"
echo ""
echo "To add an extension, create a .ts file in the extensions dir and restart the gateway."
