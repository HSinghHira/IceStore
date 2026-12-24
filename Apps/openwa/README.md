---
site: https://github.com/rmyndharis/OpenWA
source: https://github.com/rmyndharis/OpenWA
keywords: [whatsapp, api, gateway, webhooks, messaging, automation, chatbot, WAHA]
services:
  - { name: Dashboard, path: /, icon: globe }
  - { name: API docs, path: /api/docs, icon: code }
variables:
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      error, warn, info, debug or verbose.
  - name: WEBHOOK_TIMEOUT
    group: Webhooks
    default: "10000"
    description: >-
      Milliseconds to wait for a webhook to answer.
  - name: WEBHOOK_SSRF_PROTECT
    group: Webhooks
    default: "true"
    description: >-
      Set to false to allow webhooks to addresses on your own network.
---

# OpenWA

OpenWA links a WhatsApp account to your server and gives you a REST API, webhooks and a dashboard to send and receive messages from your own apps, scripts and AI agents. It is unofficial and uses the same connection as WhatsApp Web.

## Features

- Dashboard to link accounts by QR code and manage sessions
- REST API with Swagger docs and an MCP server
- Webhooks for incoming messages and events
- API keys scoped to chosen sessions and chats
- Several WhatsApp accounts at once

## How to use

1. Open OpenWA from the your dashboard.
2. Sign in with the admin API key from the app's logs.
3. Add a session and scan the QR code with WhatsApp on your phone (Linked devices).

## Before you install

On the first start OpenWA makes an admin API key, prints it once in the app's logs and saves it in the Files app at `/DATA/AppData/openwa/data/.api-key`. Sign in to the dashboard with it. The API is at `http://[ZIMAOS-IP-ADDRESS]:7712/api` and its docs at `/api/docs`. OpenWA is not Meta's official API: only use it for your own messages and people who expect them, or WhatsApp may block the number.
