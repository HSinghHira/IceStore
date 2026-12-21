---
site: https://github.com/worph/n8nmcp
source: https://github.com/worph/n8nmcp
keywords: [mcp, ai, n8n, automation, workflows]
services:
  - { name: Setup page, path: /, icon: monitor }
  - { name: MCP endpoint, path: /mcp, icon: plug }
variables:
  - name: N8N_BASE_URL
    group: n8n
    default: ""
    description: >-
      Your n8n address, like http://[ZIMAOS-IP-ADDRESS]:6111. Only used
      on the first start, before anything is saved on the setup page.
  - name: N8N_API_KEY
    group: n8n
    default: ""
    description: >-
      An n8n API key (n8n Settings, n8n API). Only used on the first
      start, before anything is saved on the setup page.
---

# n8n MCP

n8n MCP is an MCP server for [n8n](https://n8n.io). AI assistants such as Claude Code, Claude Desktop or Cursor connect to it and can then list, read, create, change and run your n8n workflows. A small setup page asks for your n8n address and API key, so there are no files to edit. It is built on the [czlonkowski/n8n-mcp](https://github.com/czlonkowski/n8n-mcp) server.

## Features

- Workflow tools: list, get, create, update, delete, activate and run workflows
- Execution history with the output of every node
- Search the n8n node catalog and read each node's settings
- Setup page with a Test connection button
- Your API key is kept on your ZimaOS and never shown again

## How to use

1. In n8n, open **Settings → n8n API** and create an API key.
2. Open n8n MCP. Type your n8n address, like `http://[ZIMAOS-IP-ADDRESS]:6111`, and paste the key.
3. Click **Test connection**, then **Save**.
4. Add the MCP server to your AI app. For Claude Code:

   ```bash
   claude mcp add --transport http n8n http://[ZIMAOS-IP-ADDRESS]:7009/mcp
   ```

## Before you install

You need n8n running first; the n8n app in IceStore works (port 6111). Use your ZimaOS address for n8n, not `localhost`: inside this app, localhost is the app itself.

There is no password on the setup page or on the MCP address. Anyone on your home network can use it to change your n8n workflows, so don't forward port 7009 to the internet. To reach it from outside, put it behind a reverse proxy or tunnel that asks for a login.

Upstream also answers Beacon discovery on UDP 9099. IceStore doesn't publish that port, because the Beacon hub isn't in the store; connect your AI app to `/mcp` directly.
