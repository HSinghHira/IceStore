---
site: https://github.com/Chaptarr/chaptarr
source: https://github.com/Chaptarr/chaptarr
keywords: [audiobooks, ebooks, books, Readarr, arr, usenet, torrents, Audiobookshelf]
variables:
  - name: Chaptarr__Postgres__Host
    group: PostgreSQL
    default: ""
    description: >-
      Address of a PostgreSQL server to use instead of the
      built-in SQLite file.
  - name: Chaptarr__Postgres__Port
    group: PostgreSQL
    default: "5432"
    description: >-
      PostgreSQL port.
  - name: Chaptarr__Postgres__User
    group: PostgreSQL
    default: ""
    description: >-
      PostgreSQL user.
  - name: Chaptarr__Postgres__Password
    group: PostgreSQL
    default: ""
    description: >-
      PostgreSQL password.
  - name: Chaptarr__Postgres__MainDb
    group: PostgreSQL
    default: "chaptarr-main"
    description: >-
      Main database name.
  - name: Chaptarr__Postgres__LogDb
    group: PostgreSQL
    default: "chaptarr-log"
    description: >-
      Log database name.
  - name: Chaptarr__Postgres__CacheDb
    group: PostgreSQL
    default: "chaptarr-cache"
    description: >-
      Cache database name.
---

# Chaptarr

Chaptarr watches for new books by the authors you follow, finds them through your indexers, sends them to your download client and files them in your library with rich metadata. It keeps audiobook and eBook editions of the same title side by side, with narrators and editions, in one instance.

## Features

- Audiobooks and eBooks in one library, with both editions of a title
- Its own metadata pipeline with narrators, editions and series
- Works with Prowlarr, usenet and torrent indexers and download clients
- Automatic search, import and renaming
- Calendar, wanted list and history like the other arr apps
- SQLite by default, PostgreSQL if you want

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8585 in your browser.
2. Set up a login under Settings, General.
3. Add a root folder for books under /DATA, then your indexers and download client.
4. Search for an author and add them.

## Before you install

Your whole /DATA folder is shared with Chaptarr, so pick your books folder and downloads folder from there. Chaptarr is not part of the Servarr team and does not use Readarr's metadata. More settings are in the Variables tab; add them in the app settings.
