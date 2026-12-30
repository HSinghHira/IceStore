---
source: https://github.com/paviro/KoShelf
keywords: [KOReader, e-reader, reading stats, highlights, books, Kobo, Kindle, Syncthing]
variables:
  - name: KOSHELF_ENABLE_AUTH
    group: Sign-in
    default: "false"
    description: >-
      Set to true to ask for a password.
  - name: KOSHELF_INCLUDE_UNREAD
    group: Library
    default: "false"
    description: >-
      Also show books you have not opened yet.
---

# KoShelf

KoShelf turns your KOReader library into a website. It reads your books folder and KOReader's own data and shows your books with covers, reading progress, highlights and notes, plus statistics and a calendar of your reading sessions. Sync the folders from your e-reader with Syncthing and KoShelf keeps up.

## Features

- Library with covers, series and progress
- Highlights and notes from KOReader
- Reading statistics and a reading calendar
- Search and filters
- Optional password sign-in

## How to use

1. Sync your KOReader books folder to /DATA/Books/KOReader and its settings folder to /DATA/AppData/koshelf/koreader-settings, for example with Syncthing.
2. Open http://[ZIMAOS-IP-ADDRESS]:8714.
3. Browse your books and reading stats.

## Before you install

Before you install: KoShelf only reads KOReader's folders. Sync them from your e-reader first. KoShelf has no password by default. Set KOSHELF_ENABLE_AUTH to true in the app settings to add one. More settings are in the Variables tab; add them in the app settings.
