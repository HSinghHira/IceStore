---
source: https://github.com/TBosak/mkfd
keywords: [RSS, feed generator, web scraping, newsletter, RSS-Bridge, FiveFilters, Atom]
variables:
  - name: PASSKEY
    group: Sign-in
    default: ""
    description: >-
      The passkey to sign in. Made on first start when empty.
  - name: COOKIE_SECRET
    group: Secrets
    default: ""
    description: >-
      Made on first start and kept in the data folder.
  - name: ENCRYPTION_KEY
    group: Secrets
    default: ""
    description: >-
      Made on first start and kept in the data folder. Do not
      change it, or stored email passwords can not be read.
---

# Mkfd

Mkfd makes RSS feeds from sources that have none. Point it at a web page and pick the parts with CSS selectors, read a JSON API, or turn an IMAP mailbox like a newsletter folder into a feed. Feeds refresh on a schedule and can call a webhook when something new appears.

## Features

- Feeds from web pages with CSS selectors, with a visual picker
- Feeds from JSON APIs
- Feeds from IMAP email folders, like newsletters
- Refresh schedules and webhooks on new items
- Works with any RSS reader

## How to use

1. Open the app log and find the CREDENTIALS box with the passkey.
2. Open http://[ZIMAOS-IP-ADDRESS]:8691 and sign in with the passkey.
3. Add a feed, pick its source and copy the feed address into your RSS reader.

## Before you install

Mkfd makes its passkey and keys on its first start. The passkey is in the CREDENTIALS box in the app log, and in AppData/mkfd/configs/.icestore. More settings are in the Variables tab; add them in the app settings.
