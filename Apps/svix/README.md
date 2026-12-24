---
site: https://www.svix.com
source: https://github.com/svix/svix-webhooks
keywords: [webhooks, webhook delivery, api, event delivery, retries, developer tools, Hookdeck, Convoy]
services:
  - { name: API docs, path: /docs, icon: file-code }
  - { name: API, path: /api/v1/, icon: code }
variables:
  - name: SVIX_RETRY_SCHEDULE
    group: Delivery
    default: "[5,300,1800,7200,18000,36000,36000]"
    description: >-
      Seconds to wait before each retry of a failed delivery.
  - name: SVIX_ENDPOINT_HTTPS_ONLY
    group: Delivery
    default: "false"
    description: >-
      Set to true so only https endpoints can be added.
  - name: SVIX_WORKER_REQUEST_TIMEOUT
    group: Delivery
    default: "30"
    description: >-
      Seconds to wait for an endpoint to answer.
  - name: SVIX_ENDPOINT_FAILURE_DISABLE_AFTER
    group: Delivery
    default: "120"
    description: >-
      Hours of failures after which an endpoint is turned off.
  - name: SVIX_DEFAULT_SIGNATURE_TYPE
    group: Delivery
    default: "hmac256"
    description: >-
      Signature type for new endpoints: hmac256 or ed25519.
  - name: SVIX_WHITELABEL_HEADERS
    group: Delivery
    default: "false"
    description: >-
      Set to true to send webhook-id and similar headers instead of
      svix-id.
  - name: SVIX_PROXY_ADDR
    group: Delivery
    default: ""
    description: >-
      A proxy for outgoing deliveries, like socks5://192.168.1.2:1080.
  - name: SVIX_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      trace, debug, info, warn or error.
---

# Svix

Svix is the open-source webhooks server. Your app hands Svix an event with one API call, and Svix delivers it to every endpoint that subscribed, signs it, retries when it fails and keeps a log of every attempt. It is an API with no web page; use it from your code with one of its SDKs. PostgreSQL is built in.

## Features

- Send webhooks to many endpoints with one API call
- Automatic retries with backoff
- Signed payloads (HMAC or Ed25519)
- Event types, filtering and channels
- Delivery logs and replay
- SDKs for JavaScript, Python, Go, Java, Ruby, Rust, PHP and more

## How to use

1. Copy the API token from the app log, in the box marked CREDENTIALS.
2. In a Svix SDK, set the server URL to `http://[ZIMAOS-IP-ADDRESS]:7463` and use the token.
3. Create an application, add endpoints and send messages.

## Before you install

Nothing needs to be set. The database, `SVIX_JWT_SECRET`, `SVIX_MAIN_SECRET` and an API token are made on the first start and kept in `secrets.env` in the app folder; back it up, `SVIX_MAIN_SECRET` can't be changed later. The queue runs in memory (upstream's one-server setup), so deliveries still waiting for a retry are lost when the container restarts; messages and logs stay in PostgreSQL. More settings are in the Variables tab and are added in the app settings.
