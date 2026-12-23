---
site: https://github.com/s1t5/mail-archiver
source: https://github.com/s1t5/mail-archiver
screenshots: [Dashboard, Search the archive]
keywords: [email, archive, imap, backup, search, mbox, Gmail, Microsoft 365]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN_USER
    group: First start
    default: "admin"
    description: >-
      The user name of the first admin.
  - name: ADMIN_PASSWORD
    group: First start
    default: ""
    description: >-
      The first admin password. Empty: one is made and shown in the log.
  - name: MailSync__IntervalMinutes
    group: Sync
    default: "15"
    description: >-
      Minutes between mail syncs.
  - name: MailSync__IgnoreSelfSignedCert
    group: Sync
    default: "false"
    description: >-
      true accepts mail servers with self-signed certificates.
  - name: Api__Enabled
    group: API
    default: "false"
    description: >-
      true turns on the REST API.
  - name: RawMessages__Enabled
    group: Storage
    default: "false"
    description: >-
      true also keeps the original message files.
  - name: OAuth__Enabled
    group: Sign-in
    default: "false"
    description: >-
      true turns on OIDC sign-in. Set OAuth__Authority, OAuth__ClientId
      and OAuth__ClientSecret too.
---

# Mail Archiver

Mail Archiver copies email from your IMAP, Microsoft 365 and Gmail accounts into one archive on your server. Search everything at once, read and export messages, import mbox and EML files, and keep mail after it is gone from the mail server.

## Features

- Archives IMAP, Microsoft 365 and Gmail accounts
- Full-text search with filters
- Import mbox and EML files
- Export and restore to a mail account
- Retention rules and attachment de-duplication
- Users with their own accounts, OIDC sign-in and an API

## How to use

1. Open the Mail Archiver log in the ZimaOS app settings and copy the admin password.
2. Sign in as admin and pick a new password.
3. Add your mail accounts under Mail Accounts.

## Before you install

Mail Archiver and PostgreSQL run in one container. Upstream ships the login admin / secure123!; this build makes a password for each install and shows it in the log.
