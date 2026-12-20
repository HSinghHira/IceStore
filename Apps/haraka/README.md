---
source: https://github.com/haraka/Haraka
keywords: [mail server, email, smtp, imap, webmail, Gmail]
screenshots: [Webmail inbox, Calendar, Admin accounts]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: HARAKA_ADMIN
    group: Setup
    default: "admin@<domain>"
    description: >-
      The first admin's address, used only on the first start.
---

# Haraka

Haraka v4 is a full mail server suite in one Node.js process. It receives and sends mail over SMTP, serves mailboxes over IMAP and JMAP, and has its own webmail with calendars and contacts, plus an admin UI for domains, accounts, aliases, mailing lists, the queue and certificates. It signs mail with DKIM and shows the DNS records your domain needs. This IceStore version builds Haraka from its v4 release source, because upstream publishes no image yet. Haraka v4 is an alpha release, and running your own mail server needs your own domain, DNS changes and an internet line that allows port 25.

## Features

- SMTP in and out, with DKIM signing
- IMAP and JMAP for mail apps
- Webmail with calendars and contacts
- Admin UI for domains, accounts, aliases and lists
- Shows and checks the DNS records you need
- Queue, bans, retention and certificate pages

## How to use

1. Set HARAKA_DOMAIN to your mail domain before the first start.
2. Open the Files app and read /DATA/AppData/haraka/data/admin.password for the first admin password.
3. Open the admin UI, sign in as admin@your domain and publish the DNS records it shows under Domains.
4. Forward router port 25 to port 7249, add accounts, then use the webmail.

## Before you install

You need your own domain whose DNS you can change.

Incoming mail needs port 25 open on your internet line and forwarded to port 7249. Many home lines block port 25, and sending mail also needs a reverse DNS (PTR) record from your provider.

Set HARAKA_DOMAIN before the first start. The first setup is made for that domain.

Haraka v4 is an alpha release.
