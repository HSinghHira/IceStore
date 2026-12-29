---
source: https://github.com/rustmailer/bichon
screenshots: [Backup]
keywords: [email archive, email, mail backup, full-text search, imap]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: BICHON_PUBLIC_URL
    group: Web
    default: "http://localhost:15630"
    description: >-
      Address people use, like https://mail-
      archive.example.com behind a reverse proxy. An https
      address turns on secure-only cookies.
  - name: BICHON_CORS_ORIGINS
    group: Web
    default: ""
    description: >-
      Other web origins allowed to call the API, comma
      separated.
  - name: BICHON_ENABLE_ACCESS_TOKEN
    group: API
    default: "false"
    description: >-
      Require an access token for the API.
  - name: BICHON_LOG_LEVEL
    group: Advanced
    default: "info"
    description: >-
      trace, debug, info, warn or error.
  - name: BICHON_ENCRYPT_PASSWORD
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that encrypts saved mail passwords. Blank means one
      is made and kept. Changing it later means typing the
      mail passwords again.
---

# Bichon

Bichon keeps a searchable archive of your email. Connect your IMAP accounts (with a password or OAuth), and it copies your mail on a schedule into a compressed, deduplicated store on ZimaOS. Search everything in seconds, read and download messages and attachments, import .eml and mbox files, and clean up the mail server once mail is safely archived.

## Features

- Archives several IMAP accounts on a schedule
- Fast full-text search with filters
- Compressed, deduplicated storage
- Import .eml and mbox files
- Web UI in 19 languages
- REST API and command-line tools

## How to use

1. Open the app and sign in with admin and admin@bichon.
2. Set a new admin password when Bichon asks.
3. Add a mail account and pick the folders to archive.

## Before you install


