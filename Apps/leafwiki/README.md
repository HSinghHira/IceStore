---
source: https://github.com/perber/leafwiki
keywords: [wiki, markdown, documentation, knowledge base, notes]
screenshots: [Page view, Editor with preview, Editor on a phone]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LEAFWIKI_ADMIN_USERNAME
    group: Sign-in
    default: "admin"
    description: >-
      The first admin's user name (only used when the admin is
      made).
  - name: LEAFWIKI_ADMIN_EMAIL
    group: Sign-in
    default: "admin@localhost"
    description: >-
      The first admin's email.
  - name: LEAFWIKI_ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The first admin's password. Empty uses the one made on the
      first start.
  - name: LEAFWIKI_PUBLIC_ACCESS
    group: Sign-in
    default: "false"
    description: >-
      true lets anyone read; editing still needs a login.
  - name: LEAFWIKI_ALLOW_INSECURE
    group: Sign-in
    default: "true"
    description: >-
      Allows login cookies over plain http. Set false behind
      HTTPS.
  - name: LEAFWIKI_ENABLE_HTTP_REMOTE_USER
    group: Sign-in
    default: "false"
    description: >-
      true trusts a user name from your reverse proxy.
  - name: LEAFWIKI_TRUSTED_PROXY_IPS
    group: Sign-in
    default: ""
    description: >-
      IP addresses of your reverse proxies.
  - name: LEAFWIKI_ACCESS_TOKEN_TIMEOUT
    group: Sign-in
    default: "15m"
    description: >-
      How long a login token lasts.
  - name: LEAFWIKI_REFRESH_TOKEN_TIMEOUT
    group: Sign-in
    default: "168h"
    description: >-
      How long you stay logged in.
  - name: LEAFWIKI_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      Your public address, like https://wiki.example.com. Needed
      for emails.
  - name: LEAFWIKI_BASE_PATH
    group: Address
    default: ""
    description: >-
      Serve LeafWiki under a sub-path, like /wiki.
  - name: LEAFWIKI_ENABLE_REVISION
    group: Pages
    default: "false"
    description: >-
      true keeps a history of page changes.
  - name: LEAFWIKI_MAX_REVISION_HISTORY
    group: Pages
    default: "100"
    description: >-
      Revisions kept per page.
  - name: LEAFWIKI_ENABLE_LINK_REFACTOR
    group: Pages
    default: "false"
    description: >-
      true fixes links when a page is renamed or moved.
  - name: LEAFWIKI_MAX_ASSET_UPLOAD_SIZE
    group: Pages
    default: "50MiB"
    description: >-
      The largest upload.
  - name: LEAFWIKI_DEFAULT_LANGUAGE
    group: Look
    default: ""
    description: >-
      en, de, es, fr or zh. Empty follows the browser.
  - name: LEAFWIKI_SNAPSHOT_INTERVAL
    group: Backups
    default: "24h"
    description: >-
      How often a backup snapshot is made; 0 means only by hand.
  - name: LEAFWIKI_SNAPSHOT_RETENTION
    group: Backups
    default: "10"
    description: >-
      How many snapshots are kept.
  - name: LEAFWIKI_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
---

# LeafWiki

LeafWiki is a lightweight wiki for teams and home labs. Pages live in a tree you order yourself and are saved as plain Markdown files, so the wiki is readable without the app. There is no database to run.

## Features

- Tree navigation with manual page order
- Markdown editor with live preview, Mermaid diagrams and paste-to-upload
- Full-text search with tags, backlinks and broken-link checks
- Admin, editor and viewer roles, two-factor login
- Optional public read-only wiki with login only for editing
- Revision history and automatic backup snapshots

## How to use

1. Find the admin login in the app log, in the CREDENTIALS box.
2. Open LeafWiki from the ZimaOS dashboard and log in.
3. Make pages in the tree and write in Markdown.

## Before you install

- **Your login is made for you**: user `admin` and a password shown in the CREDENTIALS box in the app log (also in `data/.icestore-secrets`).
- Behind a reverse proxy with HTTPS, set `LEAFWIKI_ALLOW_INSECURE` to `false` and `LEAFWIKI_TRUSTED_PROXY_IPS` to your proxy.
- The IceStore image is upstream's image plus a start script that makes the admin password, the JWT secret and the two-factor encryption key (upstream needs them set by hand).

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

LeafWiki is at http://[ZIMAOS-IP-ADDRESS]:7140.
