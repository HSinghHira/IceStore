---
site: https://github.com/Snd-R/komf
source: https://github.com/Snd-R/komf
keywords: [manga, comics, metadata, Komga, Kavita, covers, AniList, MangaUpdates]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: KOMF_KAVITA_BASE_URI
    group: Kavita
    default: ""
    description: >-
      The address of your Kavita, like http://[ZIMAOS-IP-ADDRESS]:6812.
  - name: KOMF_KAVITA_API_KEY
    group: Kavita
    default: ""
    description: >-
      Your Kavita API key, from your Kavita user settings.
  - name: KOMF_LOG_LEVEL
    group: General
    default: "INFO"
    description: >-
      How much Komf writes to the log: ERROR, WARN, INFO or DEBUG.
  - name: JAVA_TOOL_OPTIONS
    group: General
    default: ""
    description: >-
      Extra Java options, for example for lower memory use.
---

# Komf

Komf fetches metadata and covers for the comics, manga and novels in your Komga or Kavita library from sources like MangaUpdates, AniList, MyAnimeList, Comic Vine and more. It can pick up new series by itself, or you can search and match series by hand from its web page or from the Komf browser extension inside Komga and Kavita.

## Features

- Metadata and covers from MangaUpdates, AniList, MangaDex, Comic Vine, Bangumi and more
- Works with Komga and Kavita
- Picks up newly added series automatically
- Match a single series or a whole library
- Settings on its own web page, or with the browser extension inside Komga and Kavita

## How to use

1. Open Komf and go to its settings.
2. Fill in your Komga address and user, or your Kavita address and API key.
3. Turn on the metadata sources you want, and the event listener to pick up new series by itself.
4. Install the Komf browser extension to identify series right from the Komga or Kavita page.

## Before you install

Komf works next to Komga or Kavita (both are in IceStore). After the first start, open Komf and fill in your Komga address and user, or your Kavita address and API key; you can also set them with `KOMF_KOMGA_BASE_URI`, `KOMF_KOMGA_USER` and `KOMF_KOMGA_PASSWORD`. Komf has no sign-in of its own, so keep it on your home network.
