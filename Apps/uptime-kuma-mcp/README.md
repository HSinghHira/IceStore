---
source: https://github.com/DavidFuchs/mcp-uptime-kuma
keywords: [mcp, ai, uptime kuma, monitoring]
services:
  - { name: MCP endpoint, path: /mcp, icon: code }
variables:
  - name: UPTIME_KUMA_READ_ONLY
    group: Tools
    default: "false"
    description: >-
      true gives AI assistants only the read tools: they can
      look but not change anything.
  - name: MCP_AUTH_TOKEN
    group: Server
    default: ""
    description: >-
      The bearer token clients must send. Empty makes one for
      you (shown in the logs).
  - name: UPTIME_KUMA_2FA_TOKEN
    group: Uptime Kuma
    default: ""
    description: >-
      A one-time 2FA code, only for the first sign-in. With
      2FA on, a JWT is better.
  - name: UPTIME_KUMA_JWT_TOKEN
    group: Uptime Kuma
    default: ""
    description: >-
      A JWT to sign in with instead of the user name and
      password.
  - name: UPTIME_KUMA_HEADERS
    group: Uptime Kuma
    default: ""
    description: >-
      Extra headers as JSON, for an authenticating proxy in
      front of Uptime Kuma.
  - name: UPTIME_KUMA_TOOLSETS
    group: Tools
    default: ""
    description: >-
      Tool sets to offer, comma separated (like
      monitors,heartbeats). Empty offers all.
  - name: UPTIME_KUMA_INCLUDE_SECRETS
    group: Tools
    default: "false"
    description: >-
      true shows passwords and API keys in tool output instead
      of ***.
  - name: ALLOWED_ORIGIN
    group: Server
    default: "*"
    description: >-
      Browser origins allowed to call /mcp, comma separated.
  - name: TRUST_PROXY
    group: Server
    default: ""
    description: >-
      Trust X-Forwarded-For from a reverse proxy: a hop count,
      true, or a list of IPs.
  - name: RATE_LIMIT_MAX
    group: Server
    default: "1000"
    description: >-
      Requests per client IP every 15 minutes. 0 turns the
      limit off.
---

# Uptime Kuma MCP

Uptime Kuma MCP is a Model Context Protocol server for Uptime Kuma 2. Connect Claude, ChatGPT desktop, Cursor, VS Code or another MCP client, and the assistant can list monitors, read heartbeats and uptime, pause and resume checks, and add or change monitors, notifications and status pages for you. This app runs it as a shared HTTP server with its own bearer token.

## Features

- Monitors, heartbeats, uptime and response times
- Add, edit, pause and resume monitors
- Notifications, status pages, maintenance and tags
- Read-only mode and tool sets to limit what it can do
- Passwords and tokens hidden from assistant transcripts
- Bearer token, origin checks and rate limiting

## How to use

1. Set UPTIME_KUMA_URL and your Uptime Kuma user name and password in the app settings.
2. Open the app's logs and copy the MCP address and token from the box marked CREDENTIALS.
3. Add the server to your MCP client with the header Authorization: Bearer <token>.

## Before you install

This app has no web page. It is a server for AI assistants (MCP clients) at http://[ZIMAOS-IP-ADDRESS]:7187/mcp, and it needs Uptime Kuma 2 running somewhere it can reach.

The token your MCP client must send is in the app's logs (the box marked CREDENTIALS). Anyone with the token can change your monitors, so keep it private.
