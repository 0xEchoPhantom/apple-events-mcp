#!/bin/bash
# Apple Events MCP Server - Supergateway bridge on port 8787
# The cloudflared named tunnel (running separately) routes apple-events.vupham.info → localhost:8787
#
# Usage: ./start-apple-events.sh
# Endpoint: https://apple-events.vupham.info/mcp

PORT=8787

echo "=== Starting Apple Events MCP (Streamable HTTP on port $PORT) ==="

# Kill any existing instance
pkill -f "supergateway.*$PORT" 2>/dev/null
sleep 1

supergateway \
  --stdio "mcp-server-apple-events" \
  --port $PORT \
  --outputTransport streamableHttp \
  --cors \
  --logLevel info

# Note: cloudflared tunnel should be running separately (e.g., as a service)
# Config in ~/.cloudflared/config.yml routes apple-events.vupham.info → localhost:8787
