# OpenClaw Hooks API Reference

## Hook Structure

```
my-hook/
├── HOOK.md       # Metadata (YAML frontmatter) + docs
└── handler.ts    # TypeScript handler function
```

## HOOK.md Frontmatter

```yaml
---
name: my-hook
description: What this hook does
metadata:
  openclaw:
    emoji: "🔧"
    events:
      - command:/new
      - command:/reset
      - command:/stop
      - agent:bootstrap
      - gateway:startup
    requires:
      bins: ["ffmpeg"]
      env: ["MY_API_KEY"]
      os: ["darwin"]
---
```

## Handler Signature

```ts
export default async function handler(event: any) {
  // Filter events early
  if (event.action !== "/new") return;

  // event properties:
  // - event.type: event category
  // - event.action: specific action (e.g., "/new")
  // - event.sessionKey: current session
  // - event.timestamp: when fired

  // Push messages into the session:
  event.messages.push("Hook executed successfully");
}
```

## Event Types

| Event | When |
|-------|------|
| `command:/new` | Session reset via /new |
| `command:/reset` | Session reset via /reset |
| `command:/stop` | Agent stopped |
| `agent:bootstrap` | Before workspace file injection |
| `gateway:startup` | After channel initialization |

## Discovery Locations (precedence order)

1. Workspace: `<workspace>/hooks/`
2. Managed: `~/.openclaw/hooks/`
3. Bundled: shipped with OpenClaw

## CLI

```bash
openclaw hooks list              # All discovered hooks
openclaw hooks info <name>       # Hook details
openclaw hooks check             # Verify eligibility
openclaw hooks enable <name>     # Activate
openclaw hooks disable <name>    # Deactivate
```

## Bundled Hooks

- **session-memory**: Saves context to workspace on `/new`
- **bootstrap-extra-files**: Injects extra files during bootstrap
- **command-logger**: JSONL log at `~/.openclaw/logs/commands.log`
- **boot-md**: Executes `BOOT.md` on gateway startup

## Best Practices

- Return early for irrelevant events
- Never block command processing
- Catch all exceptions
- Use specific event keys, not broad listeners
