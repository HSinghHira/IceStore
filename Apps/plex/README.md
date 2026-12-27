---
site: https://www.plex.tv
source: https://github.com/linuxserver/docker-plex
keywords: [plex, media server, movies, tv shows, streaming, music, photos, home theater]
---

# Plex Media Server

Plex Media Server organizes your movies, TV shows, music and photos with posters, descriptions and subtitles, and streams them to the Plex apps on your TV, phone, tablet, console and browser, at home or away. It converts video on the fly when a device can't play the original.

## Features

- Libraries for movies, TV shows, music and photos with artwork and details
- Plex apps for smart TVs, phones, tablets, consoles and browsers
- Converts video on the fly for devices and slow connections
- Several users with managed accounts for children
- Watch from anywhere with remote access
- Live TV and DVR with a tuner, and offline downloads with Plex Pass

## How to use

1. Get a claim code at https://plex.tv/claim, set PLEX_CLAIM to it and install within 4 minutes.
2. Open Plex from the your dashboard and sign in with your Plex account.
3. Add libraries and point them at your folders under /DATA/Media.
4. Install the Plex app on your TV or phone and sign in with the same account.

## Before you install

Get a claim code at https://plex.tv/claim and put it in `PLEX_CLAIM`, then install within 4 minutes: the code links the server to your Plex account. Then open Plex, add libraries from folders under `/DATA`, and in Settings, Network, set Custom server access URLs to `http://[ZIMAOS-IP-ADDRESS]:7623` so Plex apps at home connect straight to the server.
