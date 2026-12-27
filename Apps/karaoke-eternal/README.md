---
site: https://www.karaoke-eternal.com
source: https://github.com/bhj/KaraokeEternal
screenshots: [App and player, Player]
keywords: [karaoke, party, singing, cdg, mp3+g, music, lyrics]
variables:
  - name: KES_PROXY_TRUST
    group: Server
    default: ""
    description: >-
      Proxy addresses to trust, like loopback,private, when it sits behind
      a reverse proxy for https.
  - name: KES_URL_PATH
    group: Server
    default: ""
    description: >-
      A URL prefix like /karaoke, when it sits behind a reverse proxy
      under a path.
  - name: KES_SCAN
    group: Server
    default: ""
    description: >-
      Scan media at startup: all, full, or a list of folder ids.
---

# Karaoke Eternal

Karaoke Eternal turns your music folder into a karaoke party. Guests open the app on their phones, find songs and add them to the queue, and the player on your TV shows the lyrics with a music visualizer, taking turns fairly.

## Features

- Guests search and queue songs from their own phones
- Fair round-robin queue so everyone gets a turn
- Fullscreen player for your TV with lyrics and visualizer
- MP3+G and MP4 karaoke files, with key change on the player
- Rooms, with optional passwords, and guest accounts
- Installs as an app on phones (PWA)

## How to use

1. Open Karaoke Eternal from the your dashboard and make your admin account.
2. In Account > Preferences > Media Folders, add /mnt/karaoke.
3. Open the player on the computer connected to your TV, then let guests join a room from their phones.

## Before you install

The first person to open the app makes the admin account, so open it right after installing and use a strong password. Your songs are read from `/DATA/Media/Karaoke`, mounted as `/mnt/karaoke`; add that path under Account > Preferences > Media Folders. Some player features, like the microphone visualizer and key change, need https; for that, put the app behind a reverse proxy and set `KES_PROXY_TRUST` (Variables tab). The app starts in a few seconds.
