---
site: https://github.com/Arthi-chaud/Meelo
source: https://github.com/Arthi-chaud/Meelo
screenshots: [Artist page, Album page, Song versions, Player]
keywords: [music, music server, streaming, audio, collection, Plex, Jellyfin, Navidrome]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ENABLE_USER_REGISTRATION
    group: Access
    default: "1"
    description: >-
      Set to 0 to stop new sign-ups. Make your own account first.
  - name: ALLOW_ANONYMOUS
    group: Access
    default: "0"
    description: >-
      Set to 1 to allow requests to the API without signing in.
  - name: LASTFM_API_KEY
    group: Scrobbling
    default: ""
    description: >-
      Your Last.fm API key
  - name: LASTFM_API_SECRET
    group: Scrobbling
    default: ""
    description: >-
      Your Last.fm API secret.
---

# Meelo

Meelo is a self-hosted music server made for collectors. It understands albums with many releases, songs with many versions (remixes, live, acoustic), B-sides, compilations and music videos, and keeps them apart instead of mixing them up. It fetches extra details, genres and lyrics from MusicBrainz, Wikipedia and others, and streams to your browser with on-the-fly transcoding. PostgreSQL, Meilisearch and RabbitMQ run inside this one app.

## Features

- Albums with several releases, and songs with several versions
- Music videos next to the songs
- Synced lyrics and details from MusicBrainz, Wikipedia and LrcLib
- Fast search across artists, albums and songs
- On-the-fly transcoding for the browser
- Scrobbling to ListenBrainz and Last.fm

## How to use

1. Open the app and make an account. The first account is the admin.
2. Open Settings, then Libraries, and add a library. For its path type a single dot (.), which is your whole Music folder, or a folder name inside it.
3. Start a scan. Albums and artists appear as it works.

## Before you install

The first account you make in the app is the admin. Meelo keeps its library settings in settings.json in the data folder; a default one that reads the tags in your files is made on the first start.
