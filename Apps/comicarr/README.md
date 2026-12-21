---
site: https://comicarr.com
source: https://github.com/frankieramirez/comicarr
keywords: [comics, manga, comic books, downloader, Mylar]
screenshots: [Library]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: COMICARR_LOG_LEVEL
    group: Logs
    default: ""
    description: >-
      How much Comicarr logs: 0 warnings and errors, 1 normal, 2
      everything. Left out, the level from Settings is used; set here, it
      wins over Settings on every restart.
  - name: UMASK
    group: Files
    default: "002"
    description: >-
      File permission mask for new files and folders.
---

# Comicarr

Comicarr watches the comic and manga series you follow, finds new issues through your indexers and sources, and files the downloads into a tidy library. It is built on Mylar3 with a new web app.

## Features

- Follow comic series (ComicVine, Metron) and manga (MangaDex)
- Searches Newznab and Torznab indexers and direct sources
- Sends downloads to your download client and imports them
- Renames and sorts files into your library
- Moves over an existing Mylar3 setup

## How to use

1. Open the app's logs and copy the setup token.
2. Open Comicarr, paste the token and make your admin account.
3. Add your ComicVine API key under Settings, API and providers.
4. Set your library folders under /DATA and add a series.

## Before you install

Nothing needs setting first. After the first start, open the app's logs and copy the token from the line that says `[SETUP] Setup token`, then open http://[ZIMAOS-IP-ADDRESS]:7032, paste it and make your admin account (8 or more characters). Comicarr restarts once after that. It needs a free ComicVine API key for comics. Your ZimaOS storage is shared at /DATA, so use folders like /DATA/Media/Comics, /DATA/Media/Manga and /DATA/Downloads. Most settings are on Comicarr's Settings pages; the few variables are in the Variables tab.
