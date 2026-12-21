---
source: https://github.com/worph/beacon
keywords: [mcp, ai, mcp gateway, mcp proxy, ai tools]
services:
  - { name: Web page, path: /, icon: monitor }
  - { name: MCP endpoint, path: /mcp/, icon: plug }
variables:
  - name: LOG_LEVEL
    group: General
    default: "info"
    description: >-
      debug, info, warning or error.
  - name: EXTERNAL_POLL_INTERVAL
    group: General
    default: "60"
    description: >-
      How often outside MCP servers are asked for their tools, in
      seconds.
  - name: DISCOVERY_PORT
    group: General
    default: "9099"
    description: >-
      The UDP port MCP apps answer on. Keep 9099 for the IceStore
      MCP apps.
  - name: OAUTH_REDIRECT_BASE_URL
    group: Sign-in
    default: ""
    description: >-
      The address you open Beacon at, like http://192.168.1.20:7040.
      Needed for OAuth sign-in to outside MCP servers.
  - name: PUBLIC_URL
    group: Sign-in
    default: ""
    description: >-
      The address other Beacons reach this one at, for joining
      Beacons.
---

# Beacon

Beacon finds the MCP servers running on your ZimaOS and puts all their tools behind one address. Point Claude, Cursor or another AI app at Beacon once, and every MCP app you install (Chronos MCP, Telegram MCP, Nextcloud MCP and more) shows up by itself. You can also add MCP servers from elsewhere, including ones that need an OAuth sign-in.

## Features

- Finds MCP apps on your ZimaOS by itself, every 30 seconds
- One MCP address with three small tools, so your AI app's context stays short
- Add outside MCP servers with a URL and headers, or an OAuth sign-in
- Join another Beacon to reach its servers too
- A web page that lists every server and tool it found

## How to use

1. Install Beacon and the MCP apps you want, like Chronos MCP.
2. Open Beacon to see the servers and tools it found.
3. In your AI app, add the MCP server http://[ZIMAOS-IP-ADDRESS]:7040/mcp/

## Before you install

Beacon has no password. Anyone who can reach port 7040 can call every tool it found, so keep it on your home network.

Beacon finds MCP apps on the same Docker network. IceStore apps all use the default network, so Chronos MCP, Telegram MCP, Trello MCP, Nextcloud MCP and Browser MCP show up by themselves.

For outside MCP servers that use OAuth, set OAUTH_REDIRECT_BASE_URL to the address you open Beacon at.
