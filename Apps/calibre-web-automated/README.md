---
name: Calibre-Web Automated
site: https://github.com/crocodilestick/Calibre-Web-Automated
source: https://github.com/crocodilestick/Calibre-Web-Automated
keywords: [ebooks, books, ebook library, calibre, conversion, Kindle, Calibre]
screenshots: [Library, Book details]
variables:
  - name: HARDCOVER_TOKEN
    group: Metadata
    default: ""
    description: >-
      Your Hardcover API key, to use Hardcover for book metadata. Get one at https://hardcover.app/account/api.
  - name: NETWORK_SHARE_MODE
    group: Storage
    default: "false"
    description: >-
      Set to true when the library or ingest folder is on a network share (NFS or SMB), so new files are still noticed.
  - name: CWA_WATCH_MODE
    group: Storage
    default: ""
    description: >-
      Set to poll to check the ingest folder on a timer instead of waiting for file events.
  - name: TRUSTED_PROXY_COUNT
    group: Server
    default: ""
    description: >-
      How many reverse proxies are in front of the app, so it sees the real client address.
---

# Calibre-Web Automated

Calibre-Web Automated is Calibre-Web with Calibre built in and a lot of automation added. Drop books into a folder and they are imported, converted to your favourite format and given covers and metadata, then read them in the browser or send them to your e-reader.

## Features

- Automatic import from a drop folder, with conversion to EPUB or your format of choice
- Fetches covers and metadata, and writes them into the files
- Reads in the browser, with an OPDS feed for reading apps
- Send to Kindle and Kobo sync
- Users, shelves, reading progress and statistics
- Works with an existing Calibre library, no Calibre app needed

## How to use

1. Sign in with `admin` / `admin123` and change the password at once.
2. Copy books into the ingest folder, `/DATA/AppData/calibre-web-automated/ingest`, with the Files app.
3. Find them in your library a moment later and start reading.

## Before you install

The app starts with its well-known login, `admin` / `admin123`. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7301` right after installing and change the password (Admin > edit the admin user). The library is `/DATA/Media/Calibre-Library`; a new, empty library is made there on the first start, or point that volume at a Calibre library you already have before you install. Books copied into `/DATA/AppData/calibre-web-automated/ingest` are imported and then removed from that folder. The first start takes about a minute.
