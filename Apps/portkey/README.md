---
site: https://www.portkey.page
source: https://github.com/kodehat/portkey
screenshots: [Links in groups, Links, Search, Custom page]
keywords: [start page, dashboard, bookmarks, links, homepage, Homer, Heimdall, Flame]
services:
  - { name: Start page, path: /, icon: globe }
variables:
  - name: PORTKEY_UI_TITLE
    group: Look
    default: "portkey"
    description: >-
      Title in the top bar and browser tab.
  - name: PORTKEY_UI_LAYOUTCOLUMNS
    group: Look
    default: "3"
    description: >-
      Number of columns on the front page. 0 lists everything in one column.
  - name: PORTKEY_UI_SHOWSEARCHBAR
    group: Look
    default: "true"
    description: >-
      Set to false to hide the search box.
  - name: PORTKEY_UI_SORTALPHABETICALLY
    group: Look
    default: "false"
    description: >-
      Set to true to sort links by name.
  - name: PORTKEY_SEARCH_STRINGSIMILARITY
    group: Search
    default: "true"
    description: >-
      Set to false so the search only finds exact matches.
  - name: PORTKEY_FAVICON_MODE
    group: Icons
    default: "direct"
    description: >-
      direct fetches each site's icon itself; proxied asks a favicon service
      instead.
  - name: PORTKEY_SERVER_CONTEXTPATH
    group: Server
    default: ""
    description: >-
      Set to a path like /portkey only when a reverse proxy serves it under
      that folder.
  - name: PORTKEY_SERVER_LOGLEVEL
    group: Logs
    default: "INFO"
    description: >-
      ERROR, WARN, INFO or DEBUG.
---

# Portkey

Portkey is a small, fast start page for your links. You list your links, groups and short custom pages in one config.yml file, and Portkey shows them with icons and a search box that also finds links by keyword.

## Features

- Links in groups, in one or more columns
- Search box with keywords and fuzzy matching
- Icons from emojis, your own image files or the site's favicon
- Small custom pages written in HTML
- Dark and light mode
- Very light: one small Go program

## How to use

1. Open Portkey from your dashboard to see the starter links.
2. Open /DATA/AppData/portkey/data/config.yml with the Files app and put in your own links.
3. Restart the app to load the changes.

## Before you install

Portkey shows the links in `/DATA/AppData/portkey/data/config.yml`. On first start a starter file is put there; edit it with the Files app (links, groups, keywords, custom pages) and restart the app. Put your own icon files in the `icons` folder next to it and use them as `/_/icons/<file>`. A setting in the app settings (Variables tab) wins over the same one in config.yml.
