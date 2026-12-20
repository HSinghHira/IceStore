---
source: https://github.com/dbondarchuk/pocket-caddy
keywords: [caddy, reverse proxy, pocket id, control panel, sso]
screenshots: [Dashboard, Sites, Forward auth with Pocket ID, Certificates]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: POCKET_CADDY_DOMAIN
    group: Web
    default: "http://localhost:8080"
    description: >-
      The address people use, like http://[ZIMAOS-IP-
      ADDRESS]:7245. Used for Pocket ID sign-in. Only used
      until it is saved in Settings.
  - name: SETUP_ALLOWED_CIDRS
    group: Setup
    default: ""
    description: >-
      Extra networks allowed to run the Setup wizard, like
      100.64.0.0/10. Home networks are always allowed.
  - name: SETUP_SECRET
    group: Setup
    default: ""
    description: >-
      Secret the Setup wizard asks for. Set it to run setup
      from outside your home network.
  - name: CADDY_ADMIN_URL
    group: Caddy
    default: ""
    description: >-
      Caddy remote admin address, like https://caddy.lan:2021.
      Only used until it is saved in the app.
  - name: CADDY_CLIENT_CERT
    group: Caddy
    default: ""
    description: >-
      Client certificate for Caddy (PEM text or a file path).
  - name: CADDY_CLIENT_KEY
    group: Caddy
    default: ""
    description: >-
      Client key for Caddy (PEM text or a file path).
  - name: CADDY_CA_CERT
    group: Caddy
    default: ""
    description: >-
      Caddy's certificate authority (PEM text or a file path).
  - name: POCKET_ID_URL
    group: Pocket ID
    default: ""
    description: >-
      Your Pocket ID address. Only used until it is saved in
      the app.
  - name: POCKET_ID_API_KEY
    group: Pocket ID
    default: ""
    description: >-
      Pocket ID API key.
  - name: POCKET_CADDY_AUTH_ENABLED
    group: Pocket ID
    default: "false"
    description: >-
      Require Pocket ID sign-in for Pocket-Caddy itself.
  - name: POCKET_CADDY_AUTH_GROUP
    group: Pocket ID
    default: ""
    description: >-
      Pocket ID group allowed to sign in.
  - name: ACME_EMAIL
    group: TLS
    default: ""
    description: >-
      Email for Let's Encrypt.
  - name: POCKET_CADDY_SECRET_KEY
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that encrypts saved credentials. Blank means one is
      made and kept. Never change it later.
---

# Pocket-Caddy

Pocket-Caddy is a web control panel for a Caddy server you already run. Add reverse-proxy sites, get TLS certificates (including DNS-01 with providers like Cloudflare and Porkbun), and protect sites with Pocket ID sign-in, all from the browser. It talks to Caddy over its remote admin API with mTLS, so nothing has to be installed on the Caddy machine, and it keeps its own settings and backups in SQLite.

## Features

- Add and edit reverse-proxy sites
- TLS certificates with DNS-01 providers
- Protect sites with Pocket ID (OIDC or forward auth)
- Import sites from Nginx Proxy Manager
- See served certificates and Caddy config
- Settings backups

## How to use

1. Open the app and follow the Setup wizard.
2. Connect your Caddy server's remote admin API (or make a new client certificate for it).
3. Connect Pocket ID if you want sign-in, then add your sites.

## Before you install


