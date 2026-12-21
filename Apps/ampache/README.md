---
source: https://github.com/ampache/ampache
keywords: [music, music streaming, audio, subsonic, playlists, Spotify]
screenshots: [Dashboard, Albums]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DISABLE_INOTIFYWAIT_CLEAN
    group: Advanced
    default: "0"
    description: >-
      Set 1 to stop Ampache cleaning the catalog when files change.
---

# Ampache

Ampache is a web music server. It reads the music in your ZimaOS Music folder and lets you play it in your browser or in Subsonic and Ampache apps on your phone. MariaDB is built in, and a web installer sets everything up on the first visit.

## Features

- Play your music in the browser, with playlists and smart lists
- Subsonic and Ampache APIs for phone and desktop apps
- Several users, with ratings, favourites and play history
- Live transcoding for slow connections
- Podcasts, radio streams and video

## How to use

1. Open the app's logs and copy the MySQL password shown there.
2. Open Ampache and follow the installer. The database is on localhost, user admin.
3. Add a catalog for /media and update it.

## Before you install

Ampache has a web installer. On the first start, the logs show a MySQL password for the user admin; use it in the installer with localhost as the host, then make your own Ampache admin. Do this right after installing.

Your music is read from /DATA/Media/Music (read only). Add it in Ampache as a local catalog with the path /media.
