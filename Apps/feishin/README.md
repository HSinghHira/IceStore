---
site: https://github.com/jeffvli/feishin
source: https://github.com/jeffvli/feishin
screenshots: [Album, Now playing, Artist]
keywords: [feishin, music player, navidrome, jellyfin, subsonic, opensubsonic, web player]
variables:
  - name: SERVER_NAME
    group: Server
    default: ""
    description: >-
      A name for the music server set in SERVER_URL.
  - name: SERVER_TYPE
    group: Server
    default: ""
    description: >-
      navidrome, jellyfin or subsonic, for the server set in
      SERVER_URL.
  - name: SERVER_LOCK
    group: Server
    default: "false"
    description: >-
      Set to true so people can only use the server set in
      SERVER_URL.
---

# Feishin

Feishin is a modern music player for self-hosted music servers. It plays from Navidrome, Jellyfin and OpenSubsonic servers with a fast library, smart playlists, lyrics and gapless playback.

## Features

- Navidrome Jellyfin and OpenSubsonic
- Fast library with albums artists and genres
- Synced lyrics
- Gapless playback and crossfade
- Queue and playlists

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7975.
2. Add your music server with its address, like http://192.168.1.20:4533, and sign in.
3. Browse your library and play.

## Before you install

Start the installation. It is ready in a few seconds. Type your music server address with your ZimaOS IP, not localhost. Nothing is stored here; your music stays on your music server.
