# OpenClaw Plugin API Reference

## Plugin Export Patterns

```ts
// Function pattern (simple)
export default function (api) { ... }

// Object pattern (full metadata)
export default {
  id: "my-plugin",
  name: "My Plugin",
  configSchema: {...},
  register(api) { ... }
}
```

## Manifest: `openclaw.plugin.json`

```json
{
  "id": "my-plugin",
  "configSchema": {
    "type": "object",
    "properties": {
      "apiKey": { "type": "string" }
    }
  },
  "uiHints": {
    "apiKey": { "label": "API Key", "sensitive": true }
  }
}
```

## Registration Methods

### Gateway RPC
```ts
api.registerGatewayMethod("pluginId.action", ({ respond, params }) => {
  respond(true, { ok: true });
});
```
Test via: `openclaw --dev gateway call pluginId.action --params '{}'`

### CLI Command
```ts
api.registerCli(({ program }) => {
  program.command("mycmd").action(() => console.log("Hello"));
}, { commands: ["mycmd"] });
```

### Auto-Reply Command (no LLM)
```ts
api.registerCommand({
  name: "mystatus",
  description: "Show plugin status",
  acceptsArgs: false,
  requireAuth: true,
  handler: (ctx) => ({ text: `Running! Channel: ${ctx.channel}` }),
});
```

Handler context: `senderId`, `channel`, `isAuthorizedSender`, `args`, `commandBody`, `config`.

### Background Service
```ts
api.registerService({
  id: "my-service",
  start: () => api.logger.info("ready"),
  stop: () => api.logger.info("bye"),
});
```

### Agent Tool
Follow `snake_case` naming. See https://docs.openclaw.ai/plugins/agent-tools

### Channel Plugin
```ts
api.registerChannel({
  plugin: {
    id: "acmechat",
    meta: { id: "acmechat", label: "AcmeChat", aliases: ["acme"] },
    capabilities: { chatTypes: ["direct"] },
    config: {
      listAccountIds: (cfg) => Object.keys(cfg.channels?.acmechat?.accounts ?? {}),
      resolveAccount: (cfg, accountId) => cfg.channels?.acmechat?.accounts?.[accountId ?? "default"] ?? { accountId },
    },
    outbound: {
      deliveryMode: "direct",
      sendText: async ({ text }) => ({ ok: true }),
    },
  },
});
```

### Provider Plugin (Model Auth)
```ts
api.registerProvider({
  id: "acme",
  label: "AcmeAI",
  auth: [{
    id: "oauth", label: "OAuth", kind: "oauth",
    run: async (ctx) => ({
      profiles: [{ profileId: "acme:default", credential: { type: "oauth", provider: "acme", access: "...", refresh: "...", expires: Date.now() + 3600000 }}],
      defaultModel: "acme/opus-1",
    }),
  }],
});
```

### Bundled Hooks
```ts
import { registerPluginHooksFromDir } from "openclaw/plugin-sdk";
export default function register(api) {
  registerPluginHooksFromDir(api, "./hooks");
}
```

## Plugin Discovery Order

1. Config paths: `plugins.load.paths`
2. Workspace extensions: `<workspace>/.openclaw/extensions/*.ts`
3. Global extensions: `~/.openclaw/extensions/*.ts`
4. Bundled (disabled by default)

## Config Shape

```json5
{
  plugins: {
    enabled: true,
    allow: ["voice-call"],
    deny: ["untrusted"],
    load: { paths: ["~/Projects/my-ext"] },
    entries: {
      "voice-call": { enabled: true, config: { provider: "twilio" } }
    },
    slots: { memory: "memory-core" }
  }
}
```

## Testing Plugins

Use Vitest. Place tests alongside source:

```ts
// my-plugin.test.ts
import { describe, it, expect } from "vitest";

describe("my-plugin", () => {
  it("exports register", async () => {
    const mod = await import("./index");
    expect(typeof mod.default).toBe("function");
  });
});
```

Run: `npx vitest run my-plugin.test.ts`

## CLI Management

```bash
openclaw plugins list                    # Show loaded plugins
openclaw plugins info <id>               # Plugin details
openclaw plugins install <path|npm>      # Install
openclaw plugins enable <id>             # Enable
openclaw plugins disable <id>            # Disable
openclaw plugins doctor                  # Diagnostics
```
