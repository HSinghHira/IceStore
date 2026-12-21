---
source: https://github.com/Yundera/docmost-mcp
keywords: [mcp, ai, wiki, docmost, documentation]
services:
  - { name: Settings page, path: /, icon: monitor }
  - { name: MCP endpoint, path: /mcp, icon: code }
variables:
  - name: UI_USER
    group: Sign-in
    default: "admin"
    description: >-
      The user name of the settings page.
  - name: UI_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The settings page password. Empty means the one made on the first
      start.
  - name: MCP_TOKEN
    group: Sign-in
    default: ""
    description: >-
      The bearer token AI clients must send. Empty means the one made on the
      first start. Letters, digits and . _ ~ + / = - only.
  - name: DOCMOST_TIMEOUT
    group: Docmost
    default: "30"
    description: >-
      Seconds to wait for Docmost. Only used on the first start.
  - name: DOCMOST_PAGE_CONTENT_FORMAT
    group: Docmost
    default: "markdown"
    description: >-
      The format pages are read in. Only used on the first start.
  - name: DOCMOST_CREATE_SPACE_CONFLICT_POLICY
    group: Docmost
    default: "return_existing"
    description: >-
      What making a space that already exists does. Only used on the first
      start.
  - name: DOCMOST_DUPLICATE_PAGE_CONFLICT_POLICY
    group: Docmost
    default: "auto_suffix"
    description: >-
      How a copied page is named when the name is taken. Only used on the
      first start.
  - name: DOCMOST_CLEAR_PARENT_ON_SPACE_MOVE
    group: Docmost
    default: "true"
    description: >-
      A page moved to another space leaves its parent page behind. Only used
      on the first start.
---

# Docmost MCP

Docmost MCP connects AI assistants like Claude, Cursor or VS Code to your own Docmost wiki through the Model Context Protocol (MCP). The assistant can list spaces, search, read pages as Markdown, write new pages, update, move and copy them, and add comments. It works with any self-hosted Docmost, including Docmost from IceStore, through Docmost's normal API.

## Features

- Search and read Docmost pages as Markdown
- Create, update, move and copy pages, and make spaces
- Add and resolve comments
- A settings page to enter the Docmost address and test the login
- MCP over streamable HTTP (`/mcp`) and SSE (`/sse`)

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7181` and sign in with the login from the app log (CREDENTIALS).
2. Enter your Docmost address, email and password, and press **Test**.
3. In your AI app add an MCP server with the URL `http://[ZIMAOS-IP-ADDRESS]:7181/mcp` and the header `Authorization: Bearer <MCP_TOKEN>`, with the token from the app log.

## Before you install

**You need Docmost running** (IceStore has it, on port 6147). Make a Docmost account just for the AI and give it only the spaces it may use: the AI can do anything that account can. Put the Docmost address in `DOCMOST_BASE_URL` (like `http://192.168.1.20:6147`, with your ZimaOS IP) and the account in `DOCMOST_EMAIL` and `DOCMOST_PASSWORD`, or enter them on the settings page after the install. These settings are only read on the first start; after that the settings page changes them.

The settings page login and the **MCP_TOKEN** are in the **CREDENTIALS** box in the app logs and in `icestore-secrets.env` in `/DATA/AppData/docmost-mcp/data` (open it with the Files app). Example client setup:

```json
{ "mcpServers": { "docmost": { "type": "http", "url": "http://192.168.1.20:7181/mcp", "headers": { "Authorization": "Bearer <MCP_TOKEN>" } } } }
```
