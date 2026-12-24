---
site: https://koel.dev
source: https://github.com/koel/koel
screenshots: [Web player]
keywords: [music, music streaming, audio player, playlists, podcasts, last.fm, Spotify, Subsonic, Navidrome]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: LASTFM_API_KEY
    group: Integrations
    default: ""
    description: >-
      Last.fm API key, for scrobbling and artist details.
  - name: LASTFM_API_SECRET
    group: Integrations
    default: ""
    description: >-
      Last.fm API secret.
  - name: SPOTIFY_CLIENT_ID
    group: Integrations
    default: ""
    description: >-
      Spotify client id, for album art and artist pictures.
  - name: SPOTIFY_CLIENT_SECRET
    group: Integrations
    default: ""
    description: >-
      Spotify client secret.
  - name: YOUTUBE_API_KEY
    group: Integrations
    default: ""
    description: >-
      YouTube API key, to show related videos.
  - name: FORCE_HTTPS
    group: Server
    default: "false"
    description: >-
      Set to true when Koel is behind an https reverse proxy.
  - name: MEMORY_LIMIT
    group: Server
    default: ""
    description: >-
      Memory limit in MB for scanning big libraries.
---

# Koel

Koel is a personal music streaming server. Put your music in its folder and listen from any browser with a clean, fast web player, with playlists, smart playlists, lyrics and Last.fm scrobbling. This app uses SQLite, so no separate database is needed.

## Features

- Web player with queue, playlists and smart playlists
- Albums, artists and genres from your own files
- Podcasts, radio stations and lyrics
- Last.fm, Spotify and YouTube integration
- Several users with their own playlists

## How to use

1. Copy your music into the app's music folder.
2. Open Koel from your dashboard and sign in as admin@koel.dev with the password KoelIsCool.
3. Change the password in your profile, then scan the library in the settings.

## Before you install

Put your music in the app's music folder. The first sign-in is **admin@koel.dev** with the password **KoelIsCool**: change both straight away in your profile. Then set the media path to `/music` in Settings and scan. Koel uses SQLite in the app's data folder.
