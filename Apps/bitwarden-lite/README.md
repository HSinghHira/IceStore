---
site: https://bitwarden.com/
source: https://github.com/bitwarden/server
screenshots: [Web vault]
keywords: [password manager, passwords, vault, two factor, LastPass, 1Password, Vaultwarden]
variables:
  - name: BW_DB_SERVER
    group: Database
    default: ""
    description: >-
      Host of an outside database.
  - name: BW_DB_PORT
    group: Database
    default: ""
    description: >-
      Port of the outside database.
  - name: BW_DB_DATABASE
    group: Database
    default: ""
    description: >-
      Name of the outside database.
  - name: BW_DB_USERNAME
    group: Database
    default: ""
    description: >-
      User for the outside database.
  - name: BW_DB_PASSWORD
    group: Database
    default: ""
    description: >-
      Password for the outside database.
  - name: globalSettings__disableUserRegistration
    group: Accounts
    default: "false"
    description: >-
      Set true after you made your accounts so nobody else can sign up.
  - name: adminSettings__admins
    group: Accounts
    default: ""
    description: >-
      Email addresses allowed into the System Administrator Portal at /admin,
      comma separated.
  - name: globalSettings__mail__replyToEmail
    group: Email
    default: ""
    description: >-
      Sender address for Bitwarden emails.
  - name: globalSettings__mail__smtp__host
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: globalSettings__mail__smtp__port
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: globalSettings__mail__smtp__ssl
    group: Email
    default: "false"
    description: >-
      Set true for a TLS connection to the mail server.
  - name: globalSettings__mail__smtp__username
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: globalSettings__mail__smtp__password
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: globalSettings__baseServiceUri__vault
    group: Server
    default: "https://BW_DOMAIN"
    description: >-
      The full vault address for links in emails, like https://vault.example.com.
---

# Bitwarden Lite

Bitwarden Lite is the official Bitwarden server in one small container, for personal and home use. It runs the web vault and the server that the Bitwarden apps and browser extensions sync with, and keeps your encrypted vault in a SQLite file on your own box.

## Features

- Official Bitwarden server code
- Works with every Bitwarden app and browser extension
- Web vault with password generator and Send
- Organizations and sharing
- SQLite, PostgreSQL, MySQL or SQL Server

## How to use

1. Get a free installation ID and key at https://bitwarden.com/host and put them in the app settings.
2. Open https://[ZIMAOS-IP-ADDRESS]:8368 and accept the browser warning.
3. Create your account.
4. In the Bitwarden apps, pick Self-hosted and enter the same address.

## Before you install

Before you install, get a free installation ID and key at https://bitwarden.com/host. The app does not start without them. In BW_DOMAIN, replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP address or your domain. The page uses a self-signed certificate, so your browser shows a warning you can pass. The Bitwarden apps need a trusted certificate, so for them use a reverse proxy with your own domain.
