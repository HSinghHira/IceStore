---
site: https://github.com/DerKezorm/nexbooks
source: https://github.com/DerKezorm/nexbooks
screenshots: [Library, Shelves, Audiobook player]
keywords: [ebooks, audiobooks, ebook reader, library, Calibre, Audiobookshelf, Kavita, books]
variables:
  - name: NEXBOOKS_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXBOOKS_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexbooks, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXBOOKS_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXBOOKS_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXBOOKS_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexbooks

nexbooks puts your e-books and audiobooks on your own server. Read and listen in the browser, with one book holding all its editions, a shelf for each genre and pages for authors. It can also fetch new books through your own indexers.

## Features

- Read e-books in the browser
- Play audiobooks with chapters, bookmarks and a sleep timer
- One book holds all its editions
- Shelves by genre and pages for authors
- Reading progress kept for every account
- Fetch new books through your own indexers

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8638 in your browser.
2. Open the nexbooks log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nexbooks made for itself on first start. Put your books in /DATA/Media/Books before you make a library. More settings are in the Variables tab; add them in the app settings.
