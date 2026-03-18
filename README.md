# Apple Events MCP (Self-Hosted Remote)

Self-hosted [mcp-server-apple-events](https://github.com/nicholasgriffintn/mcp-server-apple-events) exposed as a remote MCP server via Cloudflare Tunnel.

## Architecture

```
Claude Desktop (any device)
  → https://apple-events.vupham.info/mcp
  → Cloudflare Tunnel
  → localhost:8787 (supergateway)
  → mcp-server-apple-events (stdio)
  → macOS EventKit (Calendar + Reminders)
```

## Prerequisites

```bash
brew install cloudflared
npm install -g mcp-server-apple-events supergateway
```

## Setup

### 1. Grant macOS Permissions

Run this from **Terminal.app** (not VS Code) to trigger the TCC permission popup:

```bash
# This triggers the Calendar permission dialog
$(npm root -g)/mcp-server-apple-events/bin/EventKitCLI --action read-calendars

# This triggers the Reminders permission dialog
$(npm root -g)/mcp-server-apple-events/bin/EventKitCLI --action read
```

> macOS TCC permissions are tied to the parent process chain. The permission popup only appears when launched from Terminal.app.

### 2. Install Launch Agent

```bash
cp launchd/com.vupham.apple-events-mcp.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.vupham.apple-events-mcp.plist
```

### 3. Configure Cloudflare Tunnel

Add to `~/.cloudflared/config.yml`:

```yaml
ingress:
  - hostname: apple-events.yourdomain.com
    service: http://localhost:8787
```

Then add the DNS route:

```bash
cloudflared tunnel route dns <tunnel-name> apple-events.yourdomain.com
```

### 4. Connect in Claude Desktop

Add as a custom connector:
- **Name:** Apple Events
- **URL:** `https://apple-events.yourdomain.com/mcp`

## Available Tools

| Tool | Description |
|------|-------------|
| `calendar_events` | Read, create, update, delete calendar events |
| `calendar_calendars` | List available calendars |
| `reminders_tasks` | Read, create, update, delete reminders |
| `reminders_lists` | List reminder lists |
| `reminders_subtasks` | Manage subtasks |

## Troubleshooting

### "Calendar permission denied"
- The `EventKitCLI` binary needs Calendar + Reminders access in **System Settings > Privacy & Security**
- If no popup appears, run `EventKitCLI` directly from Terminal.app
- After granting permission, restart the launch agent: `launchctl kickstart -k gui/$(id -u)/com.vupham.apple-events-mcp`

### "Couldn't reach the MCP server"
- Check supergateway: `curl -s http://localhost:8787/mcp` (expect 405 = OK)
- Check tunnel: `cloudflared tunnel info <tunnel-name>`
- Check logs: `tail -f ~/Library/Logs/apple-events-mcp.log`
