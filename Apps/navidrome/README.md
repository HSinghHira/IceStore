---
site: https://www.navidrome.org
source: https://github.com/navidrome/navidrome
screenshots: [Web player, Phone player]
keywords: [music, streaming, subsonic, music server, player, Spotify, Plex, Airsonic]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ND_SCANNER_SCHEDULE
    group: Library
    default: "0"
    description: >-
      How often to scan the music folder, like 1h or @every 24h. 0 turns
      the timed scan off; it still watches for changes.
  - name: ND_ENABLESHARING
    group: Features
    default: "true"
    description: >-
      Let users share songs and albums with a link.
  - name: ND_ENABLEDOWNLOADS
    group: Features
    default: "true"
    description: >-
      Let users download songs and albums.
  - name: ND_ENABLESTARRATING
    group: Features
    default: "true"
    description: >-
      Show star ratings.
  - name: ND_ENABLETRANSCODINGCONFIG
    group: Features
    default: "false"
    description: >-
      Let admins change transcoding settings in the web page.
  - name: ND_DEFAULTLANGUAGE
    group: Look
    default: ""
    description: >-
      The language for new users, like de or fr.
  - name: ND_UIWELCOMEMESSAGE
    group: Look
    default: ""
    description: >-
      A message on the login page.
  - name: ND_SESSIONTIMEOUT
    group: Security
    default: "48h"
    description: >-
      How long a sign-in lasts.
  - name: ND_BASEURL
    group: Web
    default: ""
    description: >-
      A path prefix when a proxy serves Navidrome under a sub-path, like
      /music.
  - name: ND_LASTFM_APIKEY
    group: Services
    default: ""
    description: >-
      Your Last.fm API key, for scrobbling and artist info.
  - name: ND_LASTFM_SECRET
    group: Services
    default: ""
    description: >-
      Your Last.fm API secret.
  - name: ND_ENABLEEXTERNALSERVICES
    group: Services
    default: "true"
    description: >-
      false turns off every outside service, like Last.fm and artist
      pictures.
  - name: ND_ENABLEINSIGHTSCOLLECTOR
    group: Services
    default: "true"
    description: >-
      false stops the anonymous usage report.
  - name: ND_LOGLEVEL
    group: Logs
    default: "info"
    description: >-
      error, warn, info, debug or trace.
---

# Navidrome

Navidrome is a music server and web player for your own collection. It scans your music folder, and you can play it in the browser or in any Subsonic app on your phone.

## Features

- Fast, even with very large libraries
- A modern web player that works on phones too
- Works with dozens of Subsonic and OpenSubsonic apps
- Several users, each with their own favourites and playlists
- Transcodes on the fly for slow connections
- Last.fm scrobbling, sharing and smart playlists

## How to use

1. Put your music in /DATA/Media/Music.
2. Open Navidrome from the your dashboard and make the admin account.
3. Play music in the browser, or add the server to a Subsonic app.

## Before you install

Put your music in `/DATA/Media/Music` (or change that folder in the app settings). The first person to open Navidrome makes the admin account, so open it right after the install.
