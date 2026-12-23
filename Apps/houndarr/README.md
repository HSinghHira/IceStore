---
site: https://github.com/av1155/houndarr
source: https://github.com/av1155/houndarr
screenshots: [Dashboard, Search log, Instances]
keywords: [sonarr, radarr, lidarr, arr, missing, upgrade, search, media automation]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: HOUNDARR_SECURE_COOKIES
    group: Security
    default: "false"
    description: >-
      Set to true when you open Houndarr through HTTPS.
  - name: HOUNDARR_COOKIE_SAMESITE
    group: Security
    default: "lax"
    description: >-
      lax lets dashboard links in; strict blocks every cross-site request.
  - name: HOUNDARR_TRUSTED_PROXIES
    group: Security
    default: ""
    description: >-
      Comma-separated proxy IPs or subnets that may send X-Forwarded-For,
      like 172.18.0.0/16.
  - name: HOUNDARR_AUTH_MODE
    group: Security
    default: "builtin"
    description: >-
      builtin uses the Houndarr login; proxy trusts a header from your SSO
      proxy.
  - name: HOUNDARR_AUTH_PROXY_HEADER
    group: Security
    default: ""
    description: >-
      The header with the signed-in user name in proxy mode, like Remote-
      User.
  - name: HOUNDARR_URL_BASE
    group: Web
    default: ""
    description: >-
      A path prefix when a reverse proxy serves Houndarr under a sub-path,
      like /houndarr.
  - name: HOUNDARR_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warning or error.
  - name: HOUNDARR_LOG_RETENTION_DAYS
    group: Logs
    default: "30"
    description: >-
      Days of search log to keep. 0 keeps everything.
---

# Houndarr

Houndarr asks Sonarr, Radarr, Lidarr, Readarr and Whisparr to search for missing and cutoff-unmet items a few at a time, on a schedule, so your indexers and download client are never flooded.

## Features

- Works with Sonarr, Radarr, Lidarr, Readarr and Whisparr
- Small batches with a wait between them and an hourly cap
- Searches for missing items and for upgrades
- Cooldowns so the same item is not searched again too soon
- A dashboard with library health and a full search log
- API keys are kept encrypted

## How to use

1. Open Houndarr from the your dashboard.
2. Make your admin account on the first page.
3. Add each *arr app with its address and API key, then turn it on.

## Before you install

Nothing needs to be set. The first page asks you to make the admin account, so open it right after the install. Each *arr app needs its address and API key (Settings, General in that app).
