---
source: https://github.com/go-shiori/shiori
keywords: [bookmarks, read later, web archive, links, Pocket]
screenshots: [Bookmarks as cards, Bookmarks as a list, Settings]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SHIORI_PASSWORD
    group: Sign-in
    default: "(made for you)"
    description: >-
      Password set for the user shiori on the first start.
      Blank means one is made and printed in the log. Use
      letters and numbers only.
  - name: SHIORI_HTTP_ROOT_PATH
    group: Web
    default: "/"
    description: >-
      Path prefix when served under a sub-path behind a
      reverse proxy, like /shiori/.
  - name: SHIORI_DATABASE_URL
    group: Database
    default: ""
    description: >-
      Use PostgreSQL or MySQL instead of the built-in SQLite,
      like postgres://user:pass@host/shiori.
  - name: SHIORI_HTTP_ACCESS_LOG
    group: Advanced
    default: "true"
    description: >-
      Log every web request.
  - name: SHIORI_HTTP_SECRET_KEY
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that signs sign-ins. Blank means one is made and
      kept.
---

# Shiori

Shiori is a simple bookmark manager. Save links from the web page or the browser extension, tag and search them, and keep an offline copy of each page so it stays readable even if the site goes away. It can import bookmarks from Pocket and from browser HTML exports, and works with several user accounts.

## Features

- Save, tag and search bookmarks
- Offline archive of every saved page
- Readable text-only view
- Import from Pocket and browser bookmark files
- Browser extension
- Several accounts, light and dark theme

## How to use

1. Open the app and sign in with the user shiori and the password from the app log.
2. Add a bookmark with the + button.
3. Change your password in Settings, Accounts.

## Before you install


