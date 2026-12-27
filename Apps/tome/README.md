---
site: https://tome.bndct.sh/
source: https://github.com/bndct-devops/tome
screenshots: [The home page, The library, A book with its reading stats, Reading stats, The reading calendar]
keywords: [ebooks, library, koreader, reading stats, epub, comics, manga, opds, Calibre-Web, Kavita, Komga]
variables:
  - name: TOME_PUBLIC_URL
    group: Server
    default: ""
    description: >-
      Tome's address, like http://192.168.1.10:7584 or
      https://tome.example.com. Baked into the KOReader plugin, so set it
      behind a reverse proxy.
  - name: TOME_AUTO_IMPORT
    group: Bindery
    default: "false"
    description: >-
      Set to true to add books from the Bindery folder on a schedule.
  - name: TOME_AUTO_IMPORT_INTERVAL
    group: Bindery
    default: "300"
    description: >-
      Seconds between Bindery scans.
  - name: TOME_HARDCOVER_TOKEN
    group: Metadata
    default: ""
    description: >-
      A Hardcover API token, for metadata from Hardcover.
  - name: TOME_SCAN_WORKERS
    group: Server
    default: "1"
    description: >-
      Parallel library scan workers. Each takes about 60 to 80 MB.
  - name: TOME_MAX_UPLOAD_MB
    group: Server
    default: "4096"
    description: >-
      The largest upload allowed, in MB. 0 means no limit.
  - name: TOME_YEARBOOK_ALWAYS
    group: Features
    default: "false"
    description: >-
      Set to true to keep the Yearbook open all year.
  - name: TOME_LOG_LEVEL
    group: Server
    default: "INFO"
    description: >-
      How much to log: DEBUG, INFO, WARNING or ERROR.
---

# Tome

Tome is an ebook and comic library server built around reading. Its KOReader plugin records every reading session and syncs your place both ways, so you get real stats, goals, a reading calendar and highlights, alongside a built-in reader for EPUB, CBZ, CBR and PDF.

## Features

- KOReader plugin (TomeSync) that records sessions and syncs positions both ways, even offline
- Reading stats, streaks, goals, a calendar and a yearly Yearbook
- Built-in reader for EPUB, manga and comics (CBZ, CBR) and PDF
- Metadata from Hardcover, Google Books and OpenLibrary, with a side-by-side diff
- Series, shelves, Calibre import and a Bindery inbox for new books
- OPDS feed, several users with roles, and optional OIDC sign-in

## How to use

1. Open Tome from the your dashboard. The setup wizard opens the first time.
2. Make your admin account.
3. Add a library for /books, or upload books, and start reading.
4. To sync your e-reader, install the TomeSync KOReader plugin from Tome's settings.

## Before you install

The first person to open Tome makes the admin account, so open it right after installing. Your books are read from `/DATA/Media/Books`, mounted as `/books`; change that folder in the app settings if your library is elsewhere. New books can also go in the Bindery inbox. The app starts in under a minute.
