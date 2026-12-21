---
source: https://github.com/worph/chronos-mcp
keywords: [mcp, scheduler, cron, ai, automation]
services:
  - { name: Web page, path: /, icon: monitor }
  - { name: MCP endpoint, path: /mcp, icon: plug }
---

# Chronos MCP

Chronos MCP is a scheduler for MCP tools. Make a rule with a cron time, pick an MCP server and a tool, fill in the inputs, and Chronos calls it on time. Ask an AI for a morning summary every day at 7, or tidy a board every Friday. AI apps can also manage the rules themselves over MCP.

## Features

- Cron times down to the second
- Calls any tool on any MCP server, over HTTP or a command
- Inputs with date and time placeholders
- A web page to add rules and read the log of every run
- Its own MCP server, so AI apps can make and change rules

## How to use

1. Open Chronos MCP.
2. Add a rule with a cron time, the MCP server address, a tool name and its inputs.
3. Watch the log to see each run.

## Before you install

Chronos MCP has no password. Keep port 7041 on your home network.

Rules are saved in /DATA/AppData/chronos-mcp/data/config.json. Beacon (in IceStore) finds Chronos MCP by itself, so AI apps can manage the rules through Beacon too.
