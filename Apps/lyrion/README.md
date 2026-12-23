---
site: https://lyrion.org
source: https://github.com/LMS-Community/slimserver
screenshots: [Web interface]
keywords: [music server, squeezebox, multi-room audio, streaming, piCorePlayer, Logitech Media Server, Sonos, Roon]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: EXTRA_ARGS
    group: Server
    default: ""
    description: >-
      Extra options for the server, like --advertiseaddr=192.168.1.20
      when players can't find it.
---

# Lyrion Music Server

Lyrion Music Server, the community continuation of Logitech Media Server, streams your music library to Squeezebox players, piCorePlayer, WiiM and other compatible players around the house, all in sync. Add streaming services and radio with plugins, and control it from the web, phone apps or Home Assistant.

## Features

- Plays your own music library on every player, in sync or separately
- Works with Squeezebox, piCorePlayer, Squeezelite, UPnP and Chromecast (with plugins)
- Hundreds of plugins: Spotify, Qobuz, TIDAL, internet radio, podcasts
- Web interface plus phone apps like iPeng, Squeezer and Material Skin
- Home Assistant and remote control support

## How to use

1. Put your music in /DATA/Media/Music.
2. Open Lyrion and finish the setup wizard. Pick /music as the music folder.
3. Turn on a player on your network; it finds Lyrion by itself.

## Before you install

Lyrion uses the host network, because players find the server with a network broadcast and connect on port 3483. Its web page is on port 7913, and its command line interface (used by remote apps and Home Assistant) on 9090, so no other app may use 3483 or 9090. Music is read from `/DATA/Media/Music`. The first start opens a setup wizard; choose `/music` as the music folder.
