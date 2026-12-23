---
site: https://github.com/hudikhq/hoodik
source: https://github.com/hudikhq/hoodik
screenshots: [My files]
keywords: [cloud storage, encryption, files, e2ee, privacy, Nextcloud, Dropbox]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: JWT_SECRET
    group: Security
    default: ""
    description: >-
      Signs sign-ins. Empty: a new one each start, so you sign in again
      after a restart.
  - name: LONG_TERM_SESSION_DURATION_DAYS
    group: Security
    default: "30"
    description: >-
      Days an idle sign-in stays alive.
  - name: SSL_DISABLED
    group: Web
    default: "false"
    description: >-
      true serves plain HTTP, for use behind a proxy that does HTTPS.
  - name: MAILER_TYPE
    group: Email
    default: "none"
    description: >-
      smtp turns email on.
  - name: SMTP_ADDRESS
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_PORT
    group: Email
    default: "465"
    description: >-
      Mail server port.
  - name: SMTP_DEFAULT_FROM_EMAIL
    group: Email
    default: ""
    description: >-
      The sender address.
  - name: STORAGE_PROVIDER
    group: Storage
    default: "local"
    description: >-
      local or s3.
  - name: S3_BUCKET
    group: Storage
    default: ""
    description: >-
      The bucket name when STORAGE_PROVIDER is s3.
  - name: S3_ENDPOINT
    group: Storage
    default: ""
    description: >-
      The S3 server, for MinIO and other S3 services.
  - name: S3_ACCESS_KEY
    group: Storage
    default: ""
    description: >-
      S3 access key.
  - name: S3_SECRET_KEY
    group: Storage
    default: ""
    description: >-
      S3 secret key.
---

# Hoodik

Hoodik is a file storage app where files are encrypted in your browser before they are uploaded. The server never sees your files or their names, and you can still share them with links.

## Features

- End-to-end encryption in the browser
- Search file names without the server seeing them
- Share files with links
- Folders, uploads and downloads of any size
- Two-factor sign-in
- Local disk or S3 storage

## How to use

1. Open Hoodik from the your dashboard. The browser warns about the certificate; continue.
2. Make your account and keep the private key safe.
3. Upload files.

## Before you install

Put your ZimaOS IP address in `APP_URL` first (`https://[ZIMAOS-IP-ADDRESS]:7382`). Hoodik serves HTTPS with its own certificate, so your browser warns the first time. Keep the private key it shows when you make your account.
