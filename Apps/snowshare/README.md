---
site: https://github.com/TuroYT/snowshare
source: https://github.com/TuroYT/snowshare
keywords: [file sharing, link shortener, pastebin, upload, WeTransfer, encryption, self-hosted]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: TELEMETRY
    group: General
    default: "false"
    description: >-
      true sends anonymous usage numbers to the developer.
  - name: AUTH_TRUST_HOST
    group: Network
    default: ""
    description: >-
      true behind a reverse proxy.
  - name: TRUSTED_PROXY_COUNT
    group: Network
    default: "0"
    description: >-
      How many reverse proxies are in front, like 1.
  - name: METRICS_TOKEN
    group: General
    default: ""
    description: >-
      Turns on Prometheus metrics at /api/metrics with this Bearer
      token.
  - name: NEXT_PUBLIC_DEFAULT_LOCALE
    group: General
    default: "en"
    description: >-
      Fallback language: en, fr, es, de, it, nl or pl.
  - name: S3_BUCKET
    group: S3
    default: ""
    description: >-
      Setting it stores files in S3 instead of the uploads folder.
  - name: S3_REGION
    group: S3
    default: "us-east-1"
    description: >-
      S3 region.
  - name: S3_ACCESS_KEY_ID
    group: S3
    default: ""
    description: >-
      S3 access key.
  - name: S3_SECRET_ACCESS_KEY
    group: S3
    default: ""
    description: >-
      S3 secret key.
  - name: S3_ENDPOINT
    group: S3
    default: ""
    description: >-
      S3 address, for MinIO, Garage, R2 and others.
  - name: PLAUSIBLE_DOMAIN
    group: Analytics
    default: ""
    description: >-
      Your own Plausible site.
  - name: PLAUSIBLE_HOST
    group: Analytics
    default: ""
    description: >-
      Your own Plausible address.
  - name: NEXTAUTH_SECRET
    group: Security
    default: ""
    description: >-
      Signs sign-ins. Made for you when empty.
---

# SnowShare

SnowShare is a self-hosted place to share things: upload files of any size with resumable uploads, make short links, and paste code with syntax highlighting. Shares can expire, have a password or a download limit, and can be end-to-end encrypted. An admin panel sets quotas, anonymous sharing, OAuth sign-in, email and branding.

## Features

- File sharing with resumable uploads, expiry, passwords and download limits
- Short links and code pastes with syntax highlighting
- End-to-end encrypted shares
- Users, quotas and anonymous sharing set in the admin panel
- OAuth sign-in, SMTP and S3 storage from the admin panel

## How to use

1. Open SnowShare. The first page asks you to create the administrator account.
2. Share a file, a link or a snippet from the home page.
3. Open the admin panel for quotas, sign-up, email and branding.

## Before you install

Set `NEXTAUTH_URL` to `http://[ZIMAOS-IP-ADDRESS]:7934` with your ZimaOS IP (or your domain) before you start; sign-in and share links use it. PostgreSQL runs inside the app, and its password and the sign-in secret are made on the first start. The first page asks you to create the administrator account. Quotas, anonymous sharing, OAuth, SMTP and branding are set in the admin panel. Telemetry is off unless you set `TELEMETRY=true`.
