---
source: https://github.com/worph/trello-mcp
keywords: [mcp, trello, ai, kanban]
services:
  - { name: Web page, path: /, icon: monitor }
  - { name: MCP endpoint, path: /mcp, icon: plug }
variables:
  - name: TRELLO_API_KEY
    group: Trello
    default: ""
    description: >-
      Your Trello API key. Used until you save one on the web page.
  - name: TRELLO_TOKEN
    group: Trello
    default: ""
    description: >-
      Your Trello token. Used until you save one on the web page.
  - name: TRELLO_BOARD_ID
    group: Trello
    default: ""
    description: >-
      The board to use first.
  - name: TRELLO_WORKSPACE_ID
    group: Trello
    default: ""
    description: >-
      The workspace to use first.
---

# Trello MCP

Trello MCP is an MCP server for Trello. AI apps such as Claude or Cursor connect to it and can read and change your boards, lists, cards, checklists, comments and labels. It has more than 40 tools and a small web page for your Trello key and token.

## Features

- Boards, workspaces, lists and cards
- Comments, checklists, labels and members
- Attach images and files to cards
- Recent activity and card history
- Works with Beacon, which finds it by itself

## How to use

1. Get a Trello API key at trello.com/power-ups/admin and make a token.
2. Open Trello MCP and paste them, or set TRELLO_API_KEY and TRELLO_TOKEN.
3. In your AI app, add the MCP server http://[ZIMAOS-IP-ADDRESS]:7043/mcp

## Before you install

Trello MCP has no password. Keep port 7043 on your home network.

You need a Trello API key and token. Both are free; the web page and the upstream README show where to get them.
