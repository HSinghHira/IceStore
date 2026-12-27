---
source: https://github.com/blackcandy-org/blackcandy
screenshots: [The web player]
keywords: [music streaming, music server, audio, playlists, mp3, flac, Navidrome, Koel, Subsonic]
variables:
  - name: SECRET_KEY_BASE
    group: Server
    default: ""
    description: >-
      Your own secret key. Leave it out to use the one made on first
      start.
  - name: HTTP_PORT
    group: Server
    default: "80"
    description: >-
      The port inside the container. Keep 80 unless you know you need
      another.
---

# Black Candy

Black Candy is a self-hosted music streaming server. Point it at your music folder and listen in a clean web player or the iOS and Android apps, with albums, artists, playlists, favourites and several users.

## Features

- Clean web player that keeps playing as you browse
- Browse and search albums, artists and songs
- Playlists, favourites and a play queue
- Several users, each with their own playlists and settings
- Album and artist art from Discogs (optional)
- Apps for iPhone and Android, and plays MP3, FLAC, OGG, WAV, M4A and more

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open Black Candy from the your dashboard and sign in with that email and password.
3. Open Settings and click Sync to scan your music in /media.
4. Change the admin's email and password in Settings, Account.

## Before you install

Black Candy signs you in with an admin account made on first start: the email is `admin@admin.com` and the password is shown in the app's logs in the box marked CREDENTIALS (also saved in `/DATA/AppData/blackcandy/storage/.icestore-password`). Change both in Settings once you are in. Your music is read from `/DATA/Media/Music`, mounted as `/media`. The first start takes a minute or two.
