---
name: Actual Budget
site: https://actualbudget.org
source: https://github.com/actualbudget/actual
keywords: [budget, budgeting, envelope budgeting, personal finance, money, expenses, YNAB, Mint]
screenshots: [Budget]
variables:
  - name: ACTUAL_LOGIN_METHOD
    group: Sign-in
    default: "password"
    description: >-
      How people sign in: password, header (a trusted reverse proxy sends the user) or openid.
  - name: ACTUAL_ALLOWED_LOGIN_METHODS
    group: Sign-in
    default: "password,header,openid"
    description: >-
      The sign-in methods that may be used, separated by commas.
  - name: ACTUAL_TOKEN_EXPIRATION
    group: Sign-in
    default: "never"
    description: >-
      How long a sign-in lasts: never, openid-provider, or a number of seconds.
  - name: ACTUAL_USER_CREATION_MODE
    group: Sign-in
    default: "manual"
    description: >-
      With OpenID: manual (you add users) or login (anyone who signs in with your provider gets an account).
  - name: ACTUAL_OPENID_DISCOVERY_URL
    group: Sign in with OpenID
    default: ""
    description: >-
      Your provider's discovery address, like https://auth.example.com/.well-known/openid-configuration.
  - name: ACTUAL_OPENID_CLIENT_ID
    group: Sign in with OpenID
    default: ""
    description: >-
      The client id from your provider.
  - name: ACTUAL_OPENID_CLIENT_SECRET
    group: Sign in with OpenID
    default: ""
    description: >-
      The client secret from your provider.
  - name: ACTUAL_OPENID_SERVER_HOSTNAME
    group: Sign in with OpenID
    default: ""
    description: >-
      Actual's own https address, like https://budget.example.com, for the sign-in redirect.
  - name: ACTUAL_OPENID_PROVIDER_NAME
    group: Sign in with OpenID
    default: ""
    description: >-
      The provider name shown on the sign-in button.
  - name: ACTUAL_OPENID_ENFORCE
    group: Sign in with OpenID
    default: "false"
    description: >-
      Set to true so OpenID is the only way to sign in.
  - name: ACTUAL_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Addresses of reverse proxies whose client IP headers Actual trusts, separated by commas.
  - name: ACTUAL_TRUSTED_AUTH_PROXIES
    group: Server
    default: ""
    description: >-
      Addresses of reverse proxies allowed to sign people in with the header method.
  - name: ACTUAL_UPLOAD_FILE_SYNC_SIZE_LIMIT_MB
    group: Server
    default: "20"
    description: >-
      Largest budget file, in MB, that can be synced.
  - name: ACTUAL_UPLOAD_SYNC_ENCRYPTED_FILE_SYNC_SIZE_LIMIT_MB
    group: Server
    default: "50"
    description: >-
      Largest end-to-end encrypted budget file, in MB, that can be synced.
  - name: ACTUAL_UPLOAD_FILE_SIZE_LIMIT_MB
    group: Server
    default: "20"
    description: >-
      Largest file, in MB, that can be uploaded.
  - name: ACTUAL_SIMPLEFIN_ALLOWED_NETWORKS
    group: Bank sync
    default: ""
    description: >-
      Extra addresses SimpleFIN bank sync may reach, separated by commas.
---

# Actual Budget

Actual is a local-first personal finance app built on envelope budgeting: give every dollar a job, track your spending and see where your money goes. This is the sync server, which also serves the web app and keeps every device in step.

## Features

- Envelope budgeting with rollover and goals (templates)
- Fast transaction entry, rules, payees and split transactions
- Imports from QIF, OFX, QFX, CSV, YNAB 4 and nYNAB
- Bank sync with GoCardless, SimpleFIN and Pluggy.ai
- Reports, custom dashboards and schedules
- Works offline and syncs across devices, with optional end-to-end encryption

## How to use

1. Open Actual over https (see below) and set a server password.
2. Create a new budget, or import one from YNAB or a file.
3. Add your accounts and start giving your money jobs.

## Before you install

**Actual needs https on other devices.** The web app uses browser features that only work on https or on localhost, so `http://[ZIMAOS-IP-ADDRESS]:7286` stops with a "SharedArrayBuffer" error. Point a reverse proxy or tunnel with your domain (Nginx Proxy Manager, Caddy, Cloudflare Tunnel, Tailscale) at port 7286 and open that https address. There is no default login: the first page asks you to pick the server password, so do that right after installing. Sign-in with OpenID and the upload limits are in the Variables tab and are added in the app settings. Budgets are kept in `/DATA/AppData/actual/data`; back it up. The app is ready a few seconds after it starts.
