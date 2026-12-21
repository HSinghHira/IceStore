---
source: https://github.com/MohamedElashri/snipo
keywords: [code snippets, snippets, code, gist, GitHub Gist]
screenshots: [Snippets, Snippet view, Dark theme]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SNIPO_MASTER_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The login password. Empty uses the one made on the first
      start.
  - name: SNIPO_MASTER_PASSWORD_HASH
    group: Sign-in
    default: ""
    description: >-
      An Argon2id hash instead of a plain password.
  - name: SNIPO_SESSION_DURATION
    group: Sign-in
    default: "168h"
    description: >-
      How long you stay logged in.
  - name: SNIPO_TRUST_PROXY
    group: Network
    default: "false"
    description: >-
      true behind a reverse proxy.
  - name: SNIPO_BASE_PATH
    group: Network
    default: ""
    description: >-
      Serve Snipo under a sub-path, like /snipo.
  - name: SNIPO_ALLOWED_ORIGINS
    group: Network
    default: ""
    description: >-
      Other sites allowed to call the API (comma separated). Empty
      means only Snipo itself.
  - name: SNIPO_ENABLE_PUBLIC_SNIPPETS
    group: Features
    default: "true"
    description: >-
      false turns public snippet links off.
  - name: SNIPO_ENABLE_API_TOKENS
    group: Features
    default: "true"
    description: >-
      false turns API tokens off.
  - name: SNIPO_ENABLE_BACKUP_RESTORE
    group: Features
    default: "true"
    description: >-
      false hides backup and restore.
  - name: SNIPO_MAX_FILES_PER_SNIPPET
    group: Features
    default: "10"
    description: >-
      The most files in one snippet.
  - name: SNIPO_S3_ENABLED
    group: S3 backups
    default: "false"
    description: >-
      true sends backups to S3-compatible storage.
  - name: SNIPO_S3_ENDPOINT
    group: S3 backups
    default: ""
    description: >-
      The S3 address.
  - name: SNIPO_S3_ACCESS_KEY
    group: S3 backups
    default: ""
    description: >-
      S3 access key.
  - name: SNIPO_S3_SECRET_KEY
    group: S3 backups
    default: ""
    description: >-
      S3 secret key.
  - name: SNIPO_S3_BUCKET
    group: S3 backups
    default: ""
    description: >-
      S3 bucket.
  - name: SNIPO_S3_REGION
    group: S3 backups
    default: "us-east-1"
    description: >-
      S3 region.
  - name: SNIPO_RATE_LIMIT
    group: Limits
    default: "100"
    description: >-
      Login and API requests allowed per window.
---

# Snipo

Snipo keeps your code snippets in one place. Save snippets with one or more files, highlight them by language, sort them with tags and folders, and share single snippets with a public link. It runs as one small program with an SQLite database.

## Features

- Snippets with several files and syntax highlighting
- Tags, folders, favourites and fast search
- Public links for single snippets
- Version history for each snippet
- API tokens for scripts and editors
- Backups and restore, optionally to S3

## How to use

1. Find the password in the app log, in the CREDENTIALS box.
2. Open Snipo from the ZimaOS dashboard and log in.
3. Press New, paste your code and save.

## Before you install

- **Your password is made for you** and shown in the CREDENTIALS box in the app log (also in `data/.icestore-secrets`). Set `SNIPO_MASTER_PASSWORD` in the app settings to choose your own.
- Snipo has a single login, not separate user accounts.
- The IceStore image is upstream's image plus a start script that makes the password, session secret and encryption salt (upstream needs them set by hand). Never change the salt afterwards.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

Snipo is at http://[ZIMAOS-IP-ADDRESS]:7142.
