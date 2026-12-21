---
source: https://github.com/centrifugal/centrifugo
keywords: [websocket, real-time, pubsub, messaging, sse, push, Pusher, Socket.IO]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CENTRIFUGO_ADMIN_PASSWORD
    group: Admin
    default: "(made for you)"
    description: >-
      Admin page password. Blank means one is made and printed
      in the log.
  - name: CENTRIFUGO_HTTP_API_KEY
    group: API
    default: "(made for you)"
    description: >-
      Key for the server HTTP API (X-API-Key header).
  - name: CENTRIFUGO_CLIENT_TOKEN_HMAC_SECRET_KEY
    group: Clients
    default: "(made for you)"
    description: >-
      HMAC key that checks client JWTs.
  - name: CENTRIFUGO_CLIENT_INSECURE
    group: Clients
    default: "false"
    description: >-
      true lets clients connect without a token. Only for
      testing.
  - name: CENTRIFUGO_LOG_LEVEL
    group: Logging
    default: "info"
    description: >-
      Log detail: debug, info, warn or error.
---

# Centrifugo

Centrifugo is a fast real-time messaging server. Your apps publish messages to channels through its HTTP or gRPC API, and Centrifugo pushes them right away to every connected browser or phone over WebSocket, Server-Sent Events, HTTP streaming or WebTransport. Use it for chat, live comments, notifications, dashboards and multiplayer features. It has a built-in admin page to watch connections and send test messages.

## Features

- WebSocket, SSE, HTTP streaming and WebTransport
- Channels with history, recovery and presence
- HTTP and gRPC server API
- JWT sign-in for clients
- Admin web page
- Client SDKs for JavaScript, Dart, Swift, Java, Go and more

## How to use

1. Open the app and sign in to the admin page with the password from the app log.
2. Publish to channels with the HTTP API key from data/icestore/secrets.env.
3. Connect clients to ws://[ZIMAOS-IP-ADDRESS]:7217/connection/websocket with a JWT signed with the HMAC key.

## Before you install

Centrifugo is a building block for your own apps: it has an admin page, but no chat or app of its own.
