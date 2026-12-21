---
source: https://github.com/root-gg/plik
keywords: [file sharing, uploads, temporary files, expiring links, cli]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: PLIKD_DEFAULT_ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Password for the first admin (8 characters or more). Empty
      prints a random one in the log.
  - name: PLIKD_PLIK_DOMAIN
    group: Address
    default: ""
    description: >-
      Your public address, like https://files.example.com. Needed
      for sign-in providers.
  - name: PLIKD_SOURCE_IP_HEADER
    group: Address
    default: ""
    description: >-
      X-Forwarded-For behind a reverse proxy, so logs show the
      real IP address.
  - name: PLIKD_MAX_FILE_SIZE_STR
    group: Limits
    default: "10GB"
    description: >-
      The largest file, like 10GB or unlimited.
  - name: PLIKD_MAX_USER_SIZE_STR
    group: Limits
    default: "unlimited"
    description: >-
      How much each user may store.
  - name: PLIKD_DEFAULT_TTL_STR
    group: Limits
    default: "30d"
    description: >-
      How long uploads stay by default.
  - name: PLIKD_MAX_TTL_STR
    group: Limits
    default: "30d"
    description: >-
      The longest an upload may stay. 0 means no limit.
  - name: PLIKD_UPLOAD_WHITELIST
    group: Limits
    default: ""
    description: >-
      IP ranges allowed to upload, as a JSON list like
      ["192.168.1.0/24"].
  - name: PLIKD_FEATURE_ONE_SHOT
    group: Features
    default: "enabled"
    description: >-
      Uploads deleted after the first download: disabled, enabled,
      default or forced.
  - name: PLIKD_FEATURE_PASSWORD
    group: Features
    default: "enabled"
    description: >-
      Password-protected uploads.
  - name: PLIKD_FEATURE_STREAM
    group: Features
    default: "enabled"
    description: >-
      Streaming uploads that are never stored.
  - name: PLIKD_FEATURE_TEXT
    group: Features
    default: "enabled"
    description: >-
      The text upload dialog.
  - name: PLIKD_OIDC_PROVIDER_URL
    group: Sign-in providers
    default: ""
    description: >-
      Your OpenID Connect issuer, like https://id.example.com.
  - name: PLIKD_OIDC_CLIENT_ID
    group: Sign-in providers
    default: ""
    description: >-
      OpenID Connect client ID.
  - name: PLIKD_OIDC_CLIENT_SECRET
    group: Sign-in providers
    default: ""
    description: >-
      OpenID Connect client secret.
  - name: PLIKD_GIT_HUB_API_CLIENT_ID
    group: Sign-in providers
    default: ""
    description: >-
      GitHub OAuth app client ID.
  - name: PLIKD_GIT_HUB_API_SECRET
    group: Sign-in providers
    default: ""
    description: >-
      GitHub OAuth app secret.
  - name: PLIKD_LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      DEBUG, INFO, WARNING or CRITICAL.
---

# Plik

Plik is a temporary file upload system. Upload files from the web page or the command line, choose how long they stay, and share the link. Uploads can be one-shot, password protected, streamed or end-to-end encrypted.

## Features

- Upload from the browser or with the plik command-line client
- Expiry dates, one-shot downloads and removable uploads
- Password protection and end-to-end encryption
- Streaming uploads that are never stored on the server
- Text and Markdown comments on uploads
- Users, API tokens and sign-in with OpenID Connect, Google or GitHub

## How to use

1. Find the admin password in the app log (Plik prints it on the first start).
2. Open Plik from the ZimaOS dashboard and log in as admin.
3. Drop in files, pick the options and share the link.

## Before you install

- **Uploads need a login** (`PLIKD_FEATURE_AUTHENTICATION=forced`). Plik makes the user `admin` on the first start and prints its password once in the app log. Change it in Plik afterwards, or set `PLIKD_FEATURE_AUTHENTICATION` to `default` to allow anonymous uploads too.
- Download links work without a login, so share them with care.
- Uploads expire after 30 days by default.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

Plik is at http://[ZIMAOS-IP-ADDRESS]:7136.
