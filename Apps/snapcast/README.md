---
site: https://github.com/snapcast/snapcast
source: https://github.com/snapcast/snapcast
screenshots: [Snapweb rooms and volumes, Snapweb dark theme]
keywords: [multiroom audio, music, speakers, sync, snapserver, Sonos, mopidy, airplay]
variables:
  - name: SNAPSERVER_SOURCE
    group: Audio
    default: ""
    description: >-
      Stream source URI, for example tcp://0.0.0.0:4953?name=TCP or
      librespot:///usr/bin/librespot?name=Spotify. Blank uses the pipe in the data
      folder.
---

# Snapcast

Snapcast is a synchronous multiroom audio server. Music players such as Mopidy, MPD, librespot or AirPlay write audio into Snapcast, and every Snapclient (Raspberry Pis, phones, PCs, the browser) plays it perfectly in sync. Snapweb, the web page included here, lets you change the volume of each room, mute and group speakers, and pick the stream each group plays.

## Features

- Perfectly synced playback on every client
- Snapweb page to control rooms and volumes
- Groups of clients with their own stream
- Pipe, TCP, librespot, AirPlay and file sources
- Clients for Linux, Android, Windows, macOS and the browser
- JSON-RPC API for home automation

## How to use

1. Install snapclient on each speaker device and point it at [ZIMAOS-IP-ADDRESS] port 8418.
2. Send audio to the server, for example from Mopidy or MPD writing to /DATA/AppData/snapcast/data/snapfifo, or set SNAPSERVER_SOURCE to a TCP or librespot source.
3. Open the app (Snapweb) to set the volume of each room and group speakers.

## Before you install

Snapclients connect to port 8418 instead of the usual port 1704, so on each speaker run snapclient with --host set to your ZimaOS IP address and --port set to 8418 (replace [ZIMAOS-IP-ADDRESS] in the examples with that IP). The default source is a pipe at /DATA/AppData/snapcast/data/snapfifo for music players on this ZimaOS.
