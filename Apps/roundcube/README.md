---
site: https://roundcube.net/
source: https://github.com/roundcube/roundcubemail
keywords: [webmail, email, mail client, imap, Gmail]
screenshots: [Inbox, Compose]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ROUNDCUBEMAIL_PLUGINS
    group: General
    default: "archive,zipdownload"
    description: >-
      Plugins to turn on, comma separated, like
      archive,zipdownload,managesieve.
  - name: ROUNDCUBEMAIL_SKIN
    group: General
    default: "elastic"
    description: >-
      The look: elastic is the modern one.
  - name: ROUNDCUBEMAIL_UPLOAD_MAX_FILESIZE
    group: General
    default: "5M"
    description: >-
      Biggest attachment you can upload.
  - name: ROUNDCUBEMAIL_REQUEST_PATH
    group: General
    default: "/"
    description: >-
      Path when served under a reverse proxy.
  - name: ROUNDCUBEMAIL_USERNAME_DOMAIN
    group: Sign-in
    default: ""
    description: >-
      Domain added to user names without one, like example.com.
---

# Roundcube

Roundcube is a fast, familiar webmail client. Point it at your email provider's IMAP and SMTP servers (or your own mail server) and read, write and organise your email from any browser, with an address book, folders, filters and themes.

## Features

- Read and write email from any IMAP account
- Address book, folders, search and threads
- Rich text editor, attachments and drafts
- Spell check, themes and many languages
- Plugins for filters (managesieve), 2FA and more

## How to use

1. Set ROUNDCUBEMAIL_DEFAULT_HOST and ROUNDCUBEMAIL_SMTP_SERVER to your email provider's servers.
2. Open Roundcube.
3. Sign in with your email address and password.

## Before you install

Roundcube has no accounts of its own; you sign in with your email account through the IMAP server you set. The defaults are Gmail's servers, which need an app password.

Roundcube makes its own encryption key on the first start and keeps it in /DATA/AppData/roundcube/html.
