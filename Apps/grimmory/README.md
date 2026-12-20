---
source: https://github.com/grimmory-tools/grimmory
keywords: [ebooks, pdf, comics, library, reading, books, Calibre]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: API_DOCS_ENABLED
    group: General
    default: "false"
    description: >-
      Set true to show the API docs.
  - name: DISK_TYPE
    group: General
    default: "LOCAL"
    description: >-
      Set NETWORK when /books is on a network share.
---

# Grimmory

Grimmory (a community fork of BookLore) organises your ebook, PDF and comic collection. It fetches covers and details, lets you read in the browser, tracks progress, syncs with Kobo and KOReader, and shares books over OPDS with reading apps. MariaDB is built in, so it is one container with nothing else to set up.

## Features

- Libraries from your book folders, with covers and metadata
- Read EPUB, PDF and comics in the browser
- Shelves, smart shelves, series and reading progress
- Kobo sync, KOReader sync and an OPDS feed
- Several users, BookDrop uploads and email sending

## How to use

1. Put your books in /DATA/Media/Books.
2. Open Grimmory right away and make the admin account.
3. Add a library with the folder /books.

## Before you install

The first visit makes the admin account; do it right after installing.

Books are read from /DATA/Media/Books (mounted as /books). Add a library pointing at /books inside Grimmory.
