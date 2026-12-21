---
site: https://github.com/vavallee/bindery/wiki
source: https://github.com/vavallee/bindery
keywords: [ebooks, audiobooks, books, downloader, library, readarr, Readarr]
screenshots: [Books, Author, Calendar, Download queue]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: BINDERY_AUDIOBOOK_DIR
    group: Folders
    default: ""
    description: >-
      Where audiobooks are filed, like /DATA/Media/Audiobooks. Left out,
      they go to BINDERY_LIBRARY_DIR.
  - name: BINDERY_AUDIOBOOK_DOWNLOAD_DIR
    group: Folders
    default: ""
    description: >-
      A separate download folder for audiobook grabs. Left out, Bindery
      uses BINDERY_DOWNLOAD_DIR.
  - name: BINDERY_DOWNLOAD_PATH_REMAP
    group: Folders
    default: ""
    description: >-
      Comma-separated from:to pairs that turn the paths your download
      client reports into paths Bindery can see, like
      /downloads:/DATA/Downloads.
  - name: BINDERY_DIR_MODE
    group: Folders
    default: "0750"
    description: >-
      Permissions for folders Bindery makes: 0700, 0750, 0755 or inherit.
  - name: BINDERY_ENFORCE_TENANCY
    group: Accounts
    default: "false"
    description: >-
      Set to true so each user only sees their own authors and books.
  - name: BINDERY_API_KEY
    group: Accounts
    default: ""
    description: >-
      Sets the first API key on first start only. Left out, Bindery makes
      one; you can see and change it in Settings.
  - name: BINDERY_RATE_LIMIT_MAX_FAILURES
    group: Accounts
    default: "5"
    description: >-
      Wrong passwords allowed per account and address before sign-in is
      paused.
  - name: BINDERY_COOKIE_SECURE
    group: Server
    default: "auto"
    description: >-
      Secure flag on the sign-in cookie: auto, always or never. Use
      always behind an https proxy that does not pass X-Forwarded-Proto.
  - name: BINDERY_TRUSTED_PROXY
    group: Server
    default: ""
    description: >-
      Comma-separated IPs or ranges of your reverse proxies, so Bindery
      sees real visitor addresses.
  - name: BINDERY_URL_BASE
    group: Server
    default: ""
    description: >-
      Serve Bindery under a sub-path behind a reverse proxy, like /bindery.
  - name: BINDERY_FRAME_ANCESTORS
    group: Server
    default: ""
    description: >-
      Let a dashboard show Bindery in a frame, like 'self' or the
      dashboard's address. Left out, framing is blocked.
  - name: BINDERY_OUTBOUND_PROXY
    group: Network
    default: ""
    description: >-
      Send indexer and metadata traffic through a proxy, like
      http://proxy.lan:3128 or socks5://gluetun:1080.
  - name: BINDERY_NOTIFICATIONS_ALLOW_PRIVATE
    group: Network
    default: ""
    description: >-
      Set to 1 to let webhooks reach apps on your home network (ntfy,
      Gotify, Home Assistant).
  - name: BINDERY_DOWNLOAD_ALLOW_LOOPBACK
    group: Network
    default: ""
    description: >-
      Set to 1 when your indexer gives download links on localhost.
  - name: BINDERY_CONTACT
    group: Network
    default: ""
    description: >-
      An email or web address sent to OpenLibrary. Set it if OpenLibrary
      searches fail with error 403.
  - name: BINDERY_DOWNLOAD_RETENTION_DAYS
    group: Housekeeping
    default: "90"
    description: >-
      Days to keep finished download rows. 0 keeps them all.
  - name: BINDERY_IMAGE_CACHE_MAX_MB
    group: Housekeeping
    default: "2048"
    description: >-
      Largest size of the cover cache, in megabytes.
  - name: BINDERY_LOG_RETENTION_DAYS
    group: Logs
    default: "14"
    description: >-
      Days to keep saved log entries.
  - name: BINDERY_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much Bindery logs: debug, info, warn or error.
  - name: BINDERY_TELEMETRY_DISABLED
    group: Logs
    default: ""
    description: >-
      Set to true to turn off the daily anonymous usage ping.
---

# Bindery

Bindery follows the authors you read, searches your Usenet and torrent indexers, grabs the best release, checks it is the right book and files it where your reading and listening apps expect it. It is a fresh take on what Readarr did.

## Features

- Ebooks and audiobooks on the same book, each with its own folder
- Follows authors and searches for new books on a schedule
- Reads each file before import and refuses the wrong book
- Requester accounts for family, OIDC and proxy sign-in
- Imports from Readarr, Goodreads, Calibre and Audiobookshelf
- Metadata from OpenLibrary, Hardcover, Google Books and Audible

## How to use

1. Open Bindery and create your admin account.
2. Add your indexers (or Prowlarr) and download client in Settings.
3. Search for an author, follow them and let Bindery get the books.

## Before you install

Check `BINDERY_LIBRARY_DIR` and `BINDERY_DOWNLOAD_DIR`: they start as /DATA/Media/Books and /DATA/Downloads, and your whole ZimaOS storage is shared at /DATA, so any folder there works. Your download client must save into the download folder. Open http://[ZIMAOS-IP-ADDRESS]:7031 and make the admin account; there is no default password. Bindery runs as root inside its container so it can write the folders ZimaOS makes. More settings (audiobook folders, proxy, log level) are in the Variables tab and are added in the app settings.
