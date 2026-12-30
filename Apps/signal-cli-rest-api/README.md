---
source: https://github.com/bbernhard/signal-cli-rest-api
keywords: [Signal, messenger, REST API, notifications, Home Assistant, n8n, alerts, signal-cli]
variables:
  - name: AUTO_RECEIVE_SCHEDULE
    group: Receive
    default: ""
    description: >-
      A cron schedule to fetch new messages in normal mode, like 0
      22 * * *.
  - name: DEFAULT_SIGNAL_TEXT_MODE
    group: Send
    default: "normal"
    description: >-
      Set to styled to allow bold and italic text.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much it logs: debug, info, warn or error.
---

# Signal CLI REST API

Signal CLI REST API wraps signal-cli in a small REST API. Link it to your Signal account like a new device, or register a spare number, then send messages and attachments to people and groups, receive messages and manage groups with plain HTTP calls. Home Assistant, n8n, Uptime Kuma and many other apps can use it for Signal alerts.

## Features

- Send messages and attachments to people and groups
- Receive messages, by polling or a websocket
- Link as a second device with a QR code, or register a number
- Manage groups, contacts, profiles and reactions
- Works with Home Assistant, n8n, Uptime Kuma and more

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8678/v1/qrcodelink?device_name=zimaos in your browser.
2. In Signal on your phone, open Settings, Linked devices and scan the QR code.
3. Send a test message with a POST to http://[ZIMAOS-IP-ADDRESS]:8678/v2/send.

## Before you install

The API has no password. Anyone on your network who can reach the port can send messages as you. Do not open the port to the internet. More settings are in the Variables tab; add them in the app settings.
