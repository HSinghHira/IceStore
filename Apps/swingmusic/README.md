---
source: https://github.com/swingmx/swingmusic
keywords: [music, music player, music streaming, music library, Spotify]
screenshots: [Artist page]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SWINGMUSIC_DEVICE_NAME
    group: Server
    default: ""
    description: >-
      The name this server shows to connected apps.
  - name: SWINGMUSIC_THREADS
    group: Server
    default: "16"
    description: >-
      How many requests are served at once. Raise it when many
      devices play at the same time.
---

# Swing Music

Swing Music is a music streaming server with a polished web player. Point it at your music folder and browse by album, artist, folder or playlist, with artist pages, related artists and mixes made from what you play.

## Features

- Browse by folder, album, artist and playlist
- Artist pages, related artists and daily mixes
- Lyrics, favourites and listening stats
- Several users, each with their own favourites and playlists
- Groups album versions (deluxe, remaster) together
- Android app and installable web app

## How to use

1. Open Swing Music from the ZimaOS dashboard and make your account.
2. Pick /music as the folder to scan.
3. Wait for the first scan, then play.

## Before you install

- **Your music:** the app reads `/DATA/Media/Music` on ZimaOS, shown inside as `/music`. Put your music there, or change the folder in the app settings.
- **Make your account** on the first visit; it becomes the admin.
- The first scan of a big library takes a while.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

Swing Music is at http://[ZIMAOS-IP-ADDRESS]:7125.
