---
site: https://booklore.org/
source: https://github.com/booklore-app/booklore
screenshots: [Dashboard, Library with filters]
keywords: [ebooks, pdf, comics, library, reading, books, Calibre]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SWAGGER_ENABLED
    group: General
    default: "false"
    description: >-
      Set true to show the API docs (Swagger UI).
  - name: FORCE_DISABLE_OIDC
    group: Sign-in
    default: "false"
    description: >-
      Set true to turn off OIDC sign-in and use BookLore's own
      accounts, even when OIDC is set up in the app.
  - name: REMOTE_AUTH_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      Set true to trust a sign-in header from a reverse proxy
      (like Authelia or Authentik).
  - name: REMOTE_AUTH_CREATE_NEW_USERS
    group: Sign-in
    default: "true"
    description: >-
      With proxy sign-in on, make a BookLore user for new people.
  - name: LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      How much BookLore writes to the log: ERROR, WARN, INFO or DEBUG.
  - name: DISK_TYPE
    group: General
    default: "LOCAL"
    description: >-
      Set NETWORK when /books is on a network share.
---

# BookLore

BookLore organises your ebook, PDF and comic collection. It fetches covers and details, lets you read in the browser, tracks progress, syncs with Kobo and KOReader, and shares books over OPDS with reading apps. MariaDB is built in, so it is one container with nothing else to set up.

## Features

- Libraries from your book folders, with covers and metadata
- Read EPUB, PDF and comics in the browser
- Shelves, smart shelves, series and reading progress
- Kobo sync, KOReader sync and an OPDS feed
- Several users, BookDrop uploads and email sending

## How to use

1. Put your books in /DATA/Media/Books.
2. Open BookLore right away and make the admin account.
3. Add a library with the folder /books.

## Before you install

BookLore is in maintenance mode: its makers now build BookOrbit, which is also in IceStore, and Grimmory is a community fork of it. BookLore still gets bug and security fixes.

The first visit makes the admin account; do it right after installing.

Books are read from /DATA/Media/Books (mounted as /books). Add a library pointing at /books inside BookLore.
