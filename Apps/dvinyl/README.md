---
site: https://github.com/Kyonew/DVinyl
source: https://github.com/Kyonew/DVinyl
screenshots: [Home]
keywords: [collection, vinyl, records, cd, books, games, lego, trading cards, Discogs]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: PUBLIC_URL
    group: Web
    default: ""
    description: >-
      The public https address, for push notifications.
  - name: PUSH_CONTACT
    group: Notifications
    default: ""
    description: >-
      A mailto: or https: address the push services can reach you at.
  - name: BACKUP_DIR
    group: Backups
    default: ""
    description: >-
      A fixed folder for automatic backups. Empty: chosen on the Instance
      admin page.
  - name: IMAGE_DOWNLOAD_MIN_FREE_MB
    group: Images
    default: "500"
    description: >-
      Below this much free disk space, in MB, covers are no longer
      downloaded.
  - name: SETUP_TOKEN
    group: First start
    default: ""
    description: >-
      Your own setup token. Empty: one is made and shown in the log.
---

# DVinyl

DVinyl is a collection manager for records, CDs, cassettes, DVDs, books, games, LEGO, board games and trading cards. Scan barcodes, fetch covers and details, keep a wishlist and share collections with your family.

## Features

- Vinyl, CDs, cassettes and digital music
- Books, DVDs, games, LEGO and board games
- Pokemon, Magic and other trading cards
- Barcode scanning and cover lookups
- Wishlists and loans
- Users, roles, SSO and backups

## How to use

1. Open the DVinyl log in the ZimaOS app settings and copy the setup token.
2. Open DVinyl, paste the setup token and make the first account.
3. Add your first item or scan a barcode.

## Before you install

DVinyl needs two secrets to start, and its first-run page makes an admin for whoever opens it first. This build makes the secrets and a setup token for each install; the token is shown in the log.
