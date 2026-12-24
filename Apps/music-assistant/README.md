---
site: https://www.music-assistant.io
source: https://github.com/music-assistant/server
screenshots: [Artist page, Artists]
keywords: [music player, music library, multiroom audio, Sonos, AirPlay, Chromecast, Spotify, Squeezebox, Home Assistant, Roon]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warning or error.
---

# Music Assistant

Music Assistant brings all your music together: your own files, Spotify, Tidal, Qobuz, YouTube Music, Deezer, Plex, Jellyfin, Subsonic servers, radio and podcasts. It plays them on the speakers you already have, like Sonos, AirPlay, Chromecast, Squeezebox, DLNA and smart speakers, alone or in groups. It works on its own or together with Home Assistant.

## Features

- One library for local files and streaming services
- Plays on Sonos, AirPlay, Chromecast, Squeezebox, DLNA, Snapcast and more
- Speaker groups, crossfade and volume normalising
- Radio, podcasts and audiobooks
- Works with Home Assistant

## How to use

1. Open Music Assistant and create your account.
2. Add a music provider, like Local disk with /media/Music, or a streaming service.
3. Pick a speaker and press play.

## Before you install

Music Assistant uses the **host network**, as upstream requires, so it can find speakers on your network. Its web page is on `http://[ZIMAOS-IP-ADDRESS]:7652` (IceStore writes that port into `settings.json` on the first start; don't change it under Settings, Core, Webserver) and speakers fetch audio from port 8097. There is no default login: create your account on the first visit. Your ZimaOS `Media` folder is shared read only at `/media`; add `/media/Music` (or another folder) as a **Local disk** music provider. To connect it to Home Assistant, add the Music Assistant integration there with the address `http://[ZIMAOS-IP-ADDRESS]:7652`.
