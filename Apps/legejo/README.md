---
site: https://github.com/jularboolean/legejo
source: https://github.com/jularboolean/legejo
screenshots: [Library]
keywords: [ebooks, EPUB, ebook reader, Kobo, KOReader, OPDS, Calibre-Web, library]
variables:
  - name: LEGEJO_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach Legejo. Kobo sync and mail
      links need it.
  - name: LEGEJO_ADMIN_USER
    group: Setup
    default: ""
    description: >-
      An admin name made at the first start.
  - name: LEGEJO_ADMIN_PASSWORD
    group: Setup
    default: ""
    description: >-
      A password of your own for that admin.
---

# Legejo

Legejo is a home for your EPUB books on your own server. Read them in the browser, sort them on shelves and share shelves with others. Your Kobo and KOReader devices sync their books and reading progress, and OPDS brings the library to most reading apps.

## Features

- A web reader for your EPUB books
- Shelves of your own and shared shelves
- Kobo sync and KOReader sync
- OPDS for reading apps
- Accounts for everyone in your home
- An interface in many languages

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8665 in your browser.
2. Make the admin account. The first visitor becomes the admin.
3. Click Upload books and add your EPUB files.

## Before you install

Make the admin account right after the install. Until then anyone on your network who opens the page could make it. For Kobo sync and links in mail, set the public address on the Admin page. More settings are in the Variables tab; add them in the app settings.
