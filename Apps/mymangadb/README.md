---
site: https://github.com/FabianRolfMatthiasNoll/MyMangaDB
source: https://github.com/FabianRolfMatthiasNoll/MyMangaDB
screenshots: [Dashboard, Manga details, Editing a manga, Statistics]
keywords: [manga, collection, library, MyAnimeList, comics, tracker, books]
variables:
  - name: API_TOKEN
    group: Security
    default: ""
    description: >-
      Signs the sign-in tokens. Blank lets the backend make one and keep it in the
      data folder.
  - name: DISABLE_SSL_VERIFY
    group: Network
    default: "false"
    description: >-
      true skips certificate checks when fetching details (only behind an
      intercepting proxy).
---

# MyMangaDB

MyMangaDB keeps track of the manga you own. Add a series by title and it fetches the details, authors, genres and covers from sources like MyAnimeList, Jikan and MangaPassion, then track which volumes you have, what you still want to buy, your reading status and ratings. A dashboard and statistics show your collection at a glance, lists and a wishlist help plan purchases, and imports bring in an existing MyAnimeList list.

## Features

- Automatic details and covers from several sources
- Volume tracking, reading status and ratings
- Wishlist and next-volume reminders
- Dashboard and collection statistics
- MyAnimeList import and database export
- Admin and read-only guest accounts

## How to use

1. Open the app logs and copy the admin password from the CREDENTIALS box.
2. Open the app and sign in as admin.
3. Search for a manga, add it and mark the volumes you own.

## Before you install

Open the app logs and copy the admin password from the CREDENTIALS box. The guest account (read-only) has its own password there too.
