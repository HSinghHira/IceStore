---
site: https://mopidy.com
source: https://github.com/mopidy/mopidy
screenshots: [Iris web player]
keywords: [music server, music player, MPD, Icecast, radio, podcasts, Spotify Connect, Volumio]
variables:
  - name: MOPIDY_SCAN_ON_START
    group: Library
    default: "true"
    description: >-
      true scans the music folder for new files each time the app starts.
---

# Mopidy

Mopidy is an extensible music server. It plays your own music files, radio and podcasts, and you control it from any phone or computer with the Iris web player or any MPD app. In IceStore, Mopidy sends what it plays to a built-in Icecast stream, so you can listen in a browser, a phone app or a smart speaker that plays internet radio.

## Features

- Iris web player for phones and computers
- Plays your music folder, with search and playlists
- Internet radio (TuneIn) and podcasts
- Control with MPD apps like M.A.L.P. and ncmpcpp
- Built-in Icecast stream to listen anywhere on your network
- Many extensions for more music sources

## How to use

1. Put music in /DATA/Media/Music (or change the music folder in the app settings).
2. Open Mopidy to reach the Iris web player and scan or browse your music.
3. Listen at http://<your ZimaOS IP>:8492/mopidy.mp3 in a browser or a radio app, or turn on streaming in Iris.

## Before you install

Mopidy reads your music from /DATA/Media/Music. Change the music folder in the app settings to use another one. Music plays to a stream, not to speakers on the server. Open the stream address from the app's description in a browser or a radio app to listen.
