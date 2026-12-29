---
site: https://kometa.wiki/
source: https://github.com/linuxserver/docker-kometa
screenshots: [Overlays on show posters, Collections built by Kometa]
keywords: [plex, collections, overlays, metadata, posters, plex meta manager, tmdb, trakt]
variables:
  - name: KOMETA_TIMES
    group: Schedule
    default: "03:00"
    description: >-
      The times to run each day, comma separated, like 03:00,15:00.
  - name: KOMETA_RUN
    group: Schedule
    default: "False"
    description: >-
      Set to True to run once now, then stop the app.
  - name: KOMETA_CONFIG
    group: Advanced
    default: "/config/config.yml"
    description: >-
      Where the settings file is.
  - name: KOMETA_TESTS
    group: Advanced
    default: "False"
    description: >-
      Set to True to run only collections with test: true.
  - name: KOMETA_NO_MISSING
    group: Advanced
    default: "False"
    description: >-
      Set to True to skip the missing films and shows lists.
---

# Kometa

Kometa, once called Plex Meta Manager, connects to your Plex server and builds collections from TMDb, Trakt, IMDb, Letterboxd, MyAnimeList and more, adds overlays like resolution, HDR and ratings to posters, and fixes metadata. It runs every day at the time you choose. A small status page from IceStore shows whether it runs, what is left to set up and the end of its log.

## Features

- Collections from TMDb, Trakt, IMDb, Letterboxd and more
- Overlays for resolution, audio, HDR and ratings
- Ready-made defaults for genres, studios, awards and decades
- Runs on a daily schedule
- Status page with the last run

## How to use

1. Install the app. It puts config.yml.template in /DATA/AppData/kometa/config.
2. Copy it to config.yml and fill in your Plex address and token and a TMDb API key.
3. Restart the app. Kometa runs every day at 03:00, or at the times in KOMETA_TIMES.

## Before you install

Kometa needs a config.yml before it does anything. Make it from config.yml.template in /DATA/AppData/kometa/config. You need your Plex token and a free TMDb API key. The Kometa wiki shows how to get both.
