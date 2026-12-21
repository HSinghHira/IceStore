---
site: https://hoppscotch.io
source: https://github.com/hoppscotch/hoppscotch
keywords: [api testing, rest, graphql, websocket, http client, Postman, Insomnia]
screenshots: [REST request, Dark mode]
services:
  - { name: App, path: /, icon: globe }
  - { name: Admin dashboard, path: /admin, icon: server }
variables:
  - name: TRUST_PROXY
    group: Server
    default: "false"
    description: >-
      Set to true behind a reverse proxy, so Hoppscotch reads the visitor's
      address from X-Forwarded-For.
  - name: WHITELISTED_ORIGINS
    group: Server
    default: ""
    description: >-
      Extra addresses allowed to talk to the backend, separated by commas.
      PUBLIC_URL and the desktop app are always allowed.
  - name: VITE_SHORTCODE_BASE_URL
    group: Server
    default: ""
    description: >-
      The address used in shared request links. Empty uses PUBLIC_URL.
  - name: PROXY_APP_URL
    group: Server
    default: ""
    description: >-
      The proxy the app offers for requests the browser can't send itself,
      like https://proxy.hoppscotch.io. Empty leaves it to the admin
      dashboard.
  - name: DATA_ENCRYPTION_KEY
    group: Server
    default: ""
    description: >-
      Exactly 32 characters that encrypt the settings saved in the
      database. Empty uses the one made on the first start. Never change it
      afterwards.
  - name: VITE_APP_TOS_LINK
    group: Branding
    default: ""
    description: >-
      A link to your terms of service, shown on the sign-in screen.
  - name: VITE_APP_PRIVACY_POLICY_LINK
    group: Branding
    default: ""
    description: >-
      A link to your privacy policy, shown on the sign-in screen.
---

# Hoppscotch

Hoppscotch is a fast, open-source API development tool, an alternative to Postman and Insomnia. Send REST, GraphQL, WebSocket, SSE, MQTT and Socket.IO requests from your browser, save them in collections and share them with your team. This is the Community Edition with the web app, the admin dashboard and the backend in one app, and PostgreSQL inside.

## Features

- REST, GraphQL, WebSocket, SSE, MQTT and Socket.IO requests
- Collections, environments and request history
- Teams and shared workspaces
- Pre-request scripts and tests
- Import from Postman, Insomnia and OpenAPI
- Admin dashboard for users, teams and sign-in settings

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7277/admin` and finish the setup: pick how people sign in.
2. Sign in. The first person to sign in becomes the admin.
3. Open `http://[ZIMAOS-IP-ADDRESS]:7277` and send your first request.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7277`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7277`. The app finds its backend and admin dashboard from it.

There is no default login. Hoppscotch signs people in by email link or with GitHub, Google or Microsoft, and you choose which in the admin dashboard's setup at `http://[ZIMAOS-IP-ADDRESS]:7277/admin`; email needs your own mail server (SMTP) and the others need an OAuth app. The first person to sign in becomes the admin. Without signing in the app still works, with your requests kept in your browser. Mail, sign-in providers, rate limits and the proxy are all set in the admin dashboard; the few server settings are in the Variables tab.

The app makes its data encryption key and database password on the first start and keeps them in `/DATA/AppData/hoppscotch/data/secrets.env`, next to the database. Back that folder up. Database updates run by themselves on every start. The first start takes a minute or two.
