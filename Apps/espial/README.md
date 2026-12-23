---
site: https://github.com/jonschoning/espial
source: https://github.com/jonschoning/espial
screenshots: [Bookmarks, Add a bookmark]
keywords: [bookmarks, links, notes, read later, tags, Pinboard, Delicious]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN_USER
    group: Account
    default: "admin"
    description: >-
      The name of the first user, made on the first start only.
  - name: ARCHIVE_BACKEND
    group: Archiving
    default: "disabled"
    description: >-
      disabled, wayback-machine or archivebox. Saves a copy of each
      bookmark.
  - name: WAYBACK_MACHINE_ACCESS_KEY
    group: Archiving
    default: ""
    description: >-
      Your Internet Archive S3 access key, for wayback-machine. Set
      WAYBACK_MACHINE_SECRET_KEY too.
  - name: ARCHIVEBOX_URL
    group: Archiving
    default: ""
    description: >-
      Your ArchiveBox address, for archivebox. Set ARCHIVEBOX_USERNAME and
      ARCHIVEBOX_PASSWORD too.
  - name: ALLOW_NON_HTTP_URL_SCHEMES
    group: Bookmarks
    default: "false"
    description: >-
      true allows links that are not http or https.
  - name: SSL_ONLY
    group: Web
    default: "false"
    description: >-
      true marks the sign-in cookie secure. Only use it behind HTTPS.
  - name: IP_FROM_HEADER
    group: Web
    default: "false"
    description: >-
      true reads the visitor IP from proxy headers.
---

# Espial

Espial is a small, fast bookmark server in the style of Pinboard. Save links with tags and descriptions from a bookmarklet, keep a read-later list, write notes, and share public bookmarks.

## Features

- Bookmarks with tags, descriptions and stars
- Private, public and read-later bookmarks
- Markdown notes
- Bookmarklet and browser extension
- Import from Pinboard, Firefox and Netscape files
- RSS feeds and a tag cloud
- Optional archiving with the Wayback Machine or ArchiveBox
- Several users, dark mode

## How to use

1. Open the app log and find the CREDENTIALS box.
2. Sign in with that user and password.
3. Add the bookmarklet from settings, or import your bookmarks.

## Before you install

Espial makes the first user (admin) with its own password on the first start. Find both in the CREDENTIALS box in the app log.
