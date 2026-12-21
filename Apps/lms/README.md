---
source: https://github.com/epoupon/lms
keywords: [music, music server, subsonic, music streaming, audio]
services:
  - { name: Web App, path: /, icon: globe }
---

# LMS

LMS (Lightweight Music Server) plays your own music collection in the browser and on your phone. It reads your tags (MusicBrainz IDs, multiple artists, release types, moods), builds artist, album and track pages, makes radio-style recommendations, and serves the Subsonic / OpenSubsonic API so apps like Symfonium, DSub, Ultrasonic and Feishin can stream from it.

## Features

- Web player with playlists and radio mode
- Subsonic and OpenSubsonic API for phone and desktop apps
- Rich tag support: MusicBrainz IDs, multi-valued artists, genres, moods
- Recommendations from your own listening
- ListenBrainz and Last.fm scrobbling
- Several users with their own settings

## How to use

1. Put your music in /DATA/Media/Music.
2. Open the app and create the admin account (the first visitor does this).
3. In Settings, add a library for /music and start a scan.

## Before you install

No default login: the first person to open the page creates the admin account, so open it right after installing.

Settings such as reverse-proxy trust live in /etc/lms.conf in the image; the web admin pages cover libraries, users and scans.
