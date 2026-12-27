---
source: https://github.com/agersant/polaris
screenshots: [Album, Dark mode]
keywords: [music streaming, music server, audio, playlists, mp3, flac, Spotify, Navidrome]
variables:
  - name: POLARIS_LOG_LEVEL
    group: Logs
    default: ""
    description: >-
      How much to log: off, error, warn, info, debug or trace.
---

# Polaris

Polaris is a music streaming server built for large collections. Point it at your music folder and listen in the browser or in Android apps, with fast browsing by album, artist and genre, playlists and waveform seeking.

## Features

- Fast with very large collections, even on small machines
- Browse by folder, album, artist and genre, with search
- Playlists, shuffle and a waveform seek bar
- Several users, each with their own playlists
- Dark mode and accent colours
- Android apps (Polarios and Polaris on F-Droid) through its API

## How to use

1. Open Polaris from the your dashboard. The setup page opens the first time.
2. Make your admin user, and add /music as your music folder.
3. Wait for the first scan, then browse your albums and press play.

## Before you install

The first person to open Polaris sets it up and makes the admin user, so open it right after installing. Your music is read from `/DATA/Media/Music`, mounted as `/music`; change that folder in the app settings if your music is elsewhere, and add `/music` as the music folder in Polaris. The image is for amd64 (x86) machines only. The app starts in a few seconds.
