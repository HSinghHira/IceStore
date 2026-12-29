---
site: https://bewcloud.com
source: https://github.com/bewcloud/bewcloud
screenshots: [Files, News, Dashboard]
keywords: [personal cloud, files, WebDAV, CalDAV, CardDAV, notes, RSS, Nextcloud]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ALLOW_SIGNUPS
    group: Accounts
    default: "false"
    description: >-
      Set to true to let anyone sign up (the first account can always sign up).
  - name: ENABLE_MULTI_FACTOR
    group: Accounts
    default: "false"
    description: >-
      Set to true to let users turn on two-step sign-in and passkeys.
  - name: ENABLED_APPS
    group: Apps
    default: "dashboard,files,news,notes,photos,expenses,contacts,calendar"
    description: >-
      Apps to show, in order, comma separated.
  - name: ALLOW_PUBLIC_SHARING
    group: Files
    default: "false"
    description: >-
      Set to true to allow public links to files.
  - name: MAX_UPLOAD_SIZE_MB
    group: Files
    default: "100"
    description: >-
      Largest file you can upload
  - name: SITE_TITLE
    group: Look
    default: "bewCloud"
    description: >-
      Title shown in the browser.
---

# bewCloud

bewCloud is a simpler alternative to Nextcloud. It has a file manager with WebDAV, notes, a photo view, an RSS news reader, an expense tracker, and contacts and calendars that sync with your phone (CardDAV and CalDAV). PostgreSQL and the Radicale contacts and calendar server run inside the app.

## Features

- Files with sharing and WebDAV
- Notes and photos
- RSS news reader
- Expenses with budgets
- Contacts and calendars with CardDAV and CalDAV sync
- Two-step sign-in and passkeys

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Open bewCloud and sign up. The first account is the admin.
3. Add files, notes, feeds and contacts. On your phone, add a CalDAV or CardDAV account with the same address.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7802`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. The first account you make is the admin; nobody else can sign up unless you set `ALLOW_SIGNUPS` to `true`.
