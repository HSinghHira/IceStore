---
source: https://github.com/smp46/pingvin-share-x
keywords: [file sharing, share links, uploads, expiring links, WeTransfer]
screenshots: [Start page]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: Admin settings, path: /admin/config, icon: server }
variables:
  - name: CLAMAV_HOST
    group: Virus scans
    default: ""
    description: >-
      The address of a ClamAV server, like your ZimaOS IP address, to
      scan every upload. Empty means no scans.
  - name: CLAMAV_PORT
    group: Virus scans
    default: "3310"
    description: >-
      The port of the ClamAV server.
  - name: CADDY_DISABLED
    group: Network
    default: "false"
    description: >-
      true turns off the built-in Caddy that joins the page and the API
      on one port. Only when your own reverse proxy maps every path.
---

# Pingvin Share X

Pingvin Share X is a file sharing platform, like your own WeTransfer. Upload files, set how long they stay and who may open them, and send the link. It is the maintained fork of Pingvin Share.

## Features

- Share files with a link, with no size limit but your disk
- Expiry dates, visitor limits and passwords for shares
- Email the link to recipients
- Reverse shares: give someone a link to upload files to you
- Sign in with OpenID Connect or LDAP
- Virus scans with ClamAV, and S3 storage instead of the local disk
- 34 languages

## How to use

1. Open Pingvin Share X from the ZimaOS dashboard and sign up. The first account becomes the admin.
2. In **Administration**, **Configuration**, set the **App URL** to the address people use.
3. Upload files, choose the expiry and share the link.

## Before you install

- **Sign up right after installing.** The first account becomes the admin; turn off sign-ups in the configuration if nobody else should upload.
- **Set the App URL.** It starts as `http://localhost:3000`, which share links and emails would use. Change it in Administration, Configuration, General to http://[ZIMAOS-IP-ADDRESS]:7122 or your domain.
- Everything else (email, sign-in providers, share limits, S3) is set in the admin pages, not with variables.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.
