---
source: https://github.com/janeczku/calibre-web
keywords: [ebooks, books, reading, ebook reader, library, calibre, Kindle]
screenshots: [Library, Book details, Reading in the browser]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CW_ADMIN_PASSWORD
    group: Sign-in
    default: "(made for you)"
    description: >-
      Password for the user admin, set once on the first
      start. Blank means one is made and printed in the log.
  - name: DOCKER_MODS
    group: Extras
    default: ""
    description: >-
      linuxserver mod for e-book conversion:
      linuxserver/mods:universal-calibre (amd64 only).
---

# Calibre-Web

Calibre-Web is a clean web app to browse, read and download the e-books in an existing Calibre library. Read EPUB, PDF and comics right in the browser, search and filter by author, series, tags and ratings, edit book details and covers, send books to a Kindle by email, and give each person their own account and shelves. Kobo sync and OPDS for e-reader apps are built in.

## Features

- Browse a Calibre library by author, series and tags
- Read EPUB, PDF and comics in the browser
- Edit metadata and covers
- Send to Kindle by email
- Users, shelves and read status
- OPDS feed and Kobo sync

## How to use

1. Open the app and sign in as admin with the password from the app log.
2. Set the database folder to /books (it must hold metadata.db).
3. Browse and read your books.

## Before you install

Calibre-Web needs an existing Calibre library (a folder with metadata.db) in /DATA/Media/Books.
