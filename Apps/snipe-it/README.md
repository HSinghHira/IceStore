---
site: https://snipeitapp.com/
source: https://github.com/grokability/snipe-it
keywords: [asset management, it inventory, inventory, licenses, laptops, assets]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APP_LOCALE
    group: General
    default: "en-US"
    description: >-
      The default language.
  - name: APP_TRUSTED_PROXIES
    group: Network
    default: ""
    description: >-
      Your reverse proxy's address, or * to trust all.
  - name: MAIL_MAILER
    group: Email
    default: "smtp"
    description: >-
      smtp or log.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: MAIL_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: MAIL_TLS_VERIFY_PEER
    group: Email
    default: "true"
    description: >-
      Set false for self-signed mail server certificates.
  - name: MAIL_FROM_ADDR
    group: Email
    default: ""
    description: >-
      Who the emails come from.
  - name: MAIL_FROM_NAME
    group: Email
    default: "Snipe-IT"
    description: >-
      The sender name.
  - name: APP_KEY
    group: Advanced
    default: ""
    description: >-
      Empty uses the one made on first start. Never change it after
      setup, or stored secrets can't be read.
---

# Snipe-IT

Snipe-IT is an asset management system for IT teams, schools and homes. Track hardware, software licences, accessories and consumables, check them out to people, scan QR labels, and see the history of every item. MariaDB is built in, so it is one container with nothing else to set up.

## Features

- Hardware, licences, accessories, components and consumables
- Check-in and check-out to people and locations
- Printable QR and barcode labels
- Audits, maintenances, depreciation and reports
- LDAP and SAML sign-in, and a REST API

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in APP_URL with your ZimaOS IP.
2. Open Snipe-IT right away and finish the setup page to make the admin.
3. Add your first asset model and asset.

## Before you install

Set APP_URL to the address you open Snipe-IT at before you install; Snipe-IT uses it for links and redirects.

The first visit runs the setup page and makes the admin account, so do it right after installing.

The APP_KEY made on first start encrypts some data; it is kept in /DATA/AppData/snipe-it/icestore. Back up that folder.
