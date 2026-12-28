---
site: https://anycable.io/
source: https://github.com/anycable/anycable
keywords: [websocket, action cable, real-time, pubsub, rails, laravel, server-sent events, Pusher]
variables:
  - name: ANYCABLE_SECRET
    group: Security
    default: ""
    description: >-
      Your own application secret. Blank uses the one made on the first start.
  - name: ANYCABLE_NORPC
    group: Server
    default: "true"
    description: >-
      true runs standalone with no RPC server; false uses ANYCABLE_RPC_HOST.
  - name: ANYCABLE_RPC_HOST
    group: Server
    default: ""
    description: >-
      RPC address, for example http://192.168.1.20:3000/_anycable
  - name: ANYCABLE_PUBLIC
    group: Security
    default: "false"
    description: >-
      true allows every connection and stream without sign-in (testing only).
  - name: ANYCABLE_BROADCAST_ADAPTER
    group: Server
    default: "http"
    description: >-
      Broadcast adapters: http, redisx, redis or nats.
  - name: ANYCABLE_REDIS_URL
    group: Server
    default: ""
    description: >-
      Redis address for the redis broadcast adapters.
  - name: ANYCABLE_PATH
    group: Server
    default: "/cable"
    description: >-
      WebSocket path.
  - name: ANYCABLE_ALLOWED_ORIGINS
    group: Security
    default: ""
    description: >-
      Comma-separated list of allowed browser origins.
  - name: ANYCABLE_LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      Log level: debug, info, warn or error.
---

# AnyCable

AnyCable is a real-time server written in Go that handles WebSocket and server-sent event connections for your web apps. It speaks the Action Cable protocol, so Rails, Laravel (via Echo), Node.js and plain JavaScript clients can subscribe to streams while your app publishes messages over HTTP. This app runs it in standalone mode with signed streams and JWT sign-in, using its own secret.

## Features

- Action Cable compatible WebSocket server
- Signed and public streams with no RPC needed
- JWT authentication from the shared secret
- HTTP broadcast endpoint for publishing messages
- Server-sent events and long polling fallbacks
- Stream history and reliable delivery

## How to use

1. Open the app's log and copy the secret from the CREDENTIALS box.
2. Set the same secret as ANYCABLE_SECRET in your web app.
3. Point your clients at ws://[ZIMAOS-IP-ADDRESS]:8389/cable.
4. Publish messages from your app to http://[ZIMAOS-IP-ADDRESS]:8389/_broadcast.

## Before you install

AnyCable has no web page. The secret your web app needs is in the CREDENTIALS box of the app's log. To use an RPC server (for example a Rails app), set ANYCABLE_NORPC to false and ANYCABLE_RPC_HOST to its address.
