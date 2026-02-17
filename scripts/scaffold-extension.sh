#!/usr/bin/env bash
# Scaffold a new OpenClaw extension in the dev workspace.
# Usage: ./scaffold-extension.sh <extension-name> [--type plugin|hook|skill]

set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: scaffold-extension.sh <name> [--type plugin|hook|skill]"
  exit 1
fi

NAME="$1"
TYPE="plugin"
shift

while [[ $# -gt 0 ]]; do
  case "$1" in
    --type) TYPE="$2"; shift 2 ;;
    *) echo "Unknown: $1"; exit 1 ;;
  esac
done

DEV_WORKSPACE="${HOME}/.openclaw-dev/workspace"

case "$TYPE" in
  plugin)
    DIR="${DEV_WORKSPACE}/extensions/${NAME}"
    mkdir -p "${DIR}"

    # Create manifest
    cat > "${DIR}/openclaw.plugin.json" <<MANIFEST
{
  "id": "${NAME}",
  "configSchema": {
    "type": "object",
    "properties": {}
  }
}
MANIFEST

    # Create entry point
    cat > "${DIR}/index.ts" <<ENTRY
// OpenClaw Plugin: ${NAME}
// Docs: https://docs.openclaw.ai/tools/plugin

export default function register(api: any) {
  api.logger.info("${NAME} plugin loaded");

  // --- Gateway RPC method ---
  // api.registerGatewayMethod("${NAME}.status", ({ respond }) => {
  //   respond(true, { ok: true });
  // });

  // --- CLI command ---
  // api.registerCli(({ program }) => {
  //   program.command("${NAME}").action(() => console.log("Hello from ${NAME}"));
  // }, { commands: ["${NAME}"] });

  // --- Auto-reply command (no LLM) ---
  // api.registerCommand({
  //   name: "${NAME}",
  //   description: "Status check for ${NAME}",
  //   acceptsArgs: false,
  //   requireAuth: true,
  //   handler: (ctx) => ({ text: "${NAME} is running" }),
  // });

  // --- Background service ---
  // api.registerService({
  //   id: "${NAME}-svc",
  //   start: () => api.logger.info("${NAME} service started"),
  //   stop: () => api.logger.info("${NAME} service stopped"),
  // });
}
ENTRY

    # Create test file
    cat > "${DIR}/${NAME}.test.ts" <<TEST
import { describe, it, expect } from "vitest";

describe("${NAME} plugin", () => {
  it("exports a register function", async () => {
    const mod = await import("./index");
    expect(typeof mod.default).toBe("function");
  });
});
TEST

    echo "Plugin scaffolded at: ${DIR}/"
    echo "Files: index.ts, openclaw.plugin.json, ${NAME}.test.ts"
    ;;

  hook)
    DIR="${DEV_WORKSPACE}/hooks/${NAME}"
    mkdir -p "${DIR}"

    cat > "${DIR}/HOOK.md" <<HOOKMD
---
name: ${NAME}
description: Custom hook for ${NAME}
metadata:
  openclaw:
    emoji: "🔧"
    events:
      - command:/new
---

# ${NAME}

Custom hook triggered on /new command.
HOOKMD

    cat > "${DIR}/handler.ts" <<HANDLER
// Hook handler for ${NAME}
// Docs: https://docs.openclaw.ai/automation/hooks

export default async function handler(event: any) {
  // Filter events early
  if (event.action !== "/new") return;

  console.log("${NAME} hook triggered:", event.type, event.action);

  // Push a message into the session
  // event.messages.push("Hook ${NAME} executed");
}
HANDLER

    echo "Hook scaffolded at: ${DIR}/"
    echo "Files: HOOK.md, handler.ts"
    ;;

  skill)
    DIR="${DEV_WORKSPACE}/skills/${NAME}"
    mkdir -p "${DIR}"

    cat > "${DIR}/SKILL.md" <<SKILLMD
---
name: ${NAME}
description: Custom skill for ${NAME}
---

# ${NAME}

Custom skill.
SKILLMD

    echo "Skill scaffolded at: ${DIR}/"
    echo "Files: SKILL.md"
    ;;

  *)
    echo "Unknown type: ${TYPE}. Use: plugin, hook, or skill."
    exit 1
    ;;
esac

echo ""
echo "Next: restart the dev gateway to pick up changes."
echo "  openclaw --dev gateway restart"
