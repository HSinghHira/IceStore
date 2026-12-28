---
site: https://clickclack.chat
source: https://github.com/openclaw/clickclack
screenshots: [Channel]
keywords: [team chat, chat, bots, AI agents, Slack, Discord, Mattermost, self-hosted]
variables:
  - name: ADMIN_NAME
    group: First account
    default: "Admin"
    description: >-
      Display name of the first account.
  - name: CLICKCLACK_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      Your https address when ClickClack is behind a reverse proxy (needed for
      GitHub sign-in). Leave blank for plain http on your network.
  - name: CLICKCLACK_PASSWORD_AUTH_ENABLED
    group: Sign-in
    default: "true"
    description: >-
      Email or handle plus password sign-in.
  - name: CLICKCLACK_GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client ID.
  - name: CLICKCLACK_GITHUB_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client secret.
  - name: CLICKCLACK_GITHUB_ALLOWED_ORG
    group: Sign-in
    default: ""
    description: >-
      Only members of this GitHub organisation can sign in.
  - name: CLICKCLACK_DB
    group: Storage
    default: ""
    description: >-
      Database URL. Blank uses SQLite in the data folder; postgres://... for
      PostgreSQL.
  - name: CLICKCLACK_UPLOADS
    group: Storage
    default: ""
    description: >-
      Upload storage. Blank uses the data folder; r2://bucket/prefix for
      Cloudflare R2.
  - name: CLICKCLACK_PUSHOVER_API_TOKEN
    group: Notifications
    default: ""
    description: >-
      Pushover application token for phone notifications.
  - name: CLICKCLACK_METRICS_ENABLED
    group: Advanced
    default: "false"
    description: >-
      Prometheus metrics at /metrics.
---

# ClickClack

ClickClack is a team chat with workspaces, channels, threads, direct messages, search and file uploads, built so people and bots share the same rooms. It runs as one Go server with the web app built in and SQLite for storage, has a CLI for administration and backups, a TypeScript SDK and a REST and WebSocket API for bots, and desktop apps for macOS, Windows and Linux.

## Features

- Workspaces, channels, threads and direct messages
- Full-text search and file uploads
- Bots with scoped tokens, SDK and REST and WebSocket API
- Moderation and admin CLI with backups and exports
- Desktop apps and phone notifications
- One small server with SQLite

## How to use

1. Open the app logs and copy the email and password from the CREDENTIALS box.
2. Open http://[ZIMAOS-IP-ADDRESS]:8438/app and sign in.
3. Change your password in the account settings, then invite your team or add a bot.

## Before you install

Open the app logs and copy the email and password from the CREDENTIALS box. You need them to sign in at /app. New people are added by an admin. For more accounts with passwords, open a terminal for the app and run clickclack admin user create and clickclack admin user set-password.
