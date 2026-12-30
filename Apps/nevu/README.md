---
source: https://github.com/Ipmake/NevuForPlex
screenshots: [Show page, Library rows]
keywords: [Plex, Plex client, media player, movies, TV shows, web UI, Plex Web]
variables:
  - name: DISABLE_TLS_VERIFY
    group: Plex
    default: "false"
    description: >-
      Set to true if your Plex server uses a certificate that can
      not be checked.
  - name: DISABLE_NEVU_SYNC
    group: Features
    default: "false"
    description: >-
      Set to true to turn off watch together sync.
  - name: DISABLE_GLOBAL_REVIEWS
    group: Features
    default: "false"
    description: >-
      Set to true to turn off reviews shared with other Nevu
      users.
  - name: DISABLE_REQUEST_LOGGING
    group: Features
    default: "false"
    description: >-
      Set to true to stop logging every request.
---

# Nevu for Plex

Nevu is a complete redesign of the Plex web interface, built on the Plex Media Server API. It has its own web server, so you open it in a browser on your computer and sign in with your Plex account. It supports movie and TV show libraries, plays media, and keeps the same audio and subtitle language from one episode to the next.

## Features

- Modern, immersive interface for movies and TV shows
- Plays media straight from your Plex server
- Keeps the same audio and subtitle language across episodes
- Browse libraries and search
- Watch together sync and reviews, each can be turned off

## How to use

1. Fill in PLEX_SERVER with the address of your Plex server before you install.
2. Open http://[ZIMAOS-IP-ADDRESS]:8670 in your browser on a computer.
3. Sign in with your Plex account.

## Before you install

Before you install, fill in PLEX_SERVER with the address of your Plex server, like http://192.168.1.20:32400 (port 32400 on the machine that runs Plex). Nevu is made for desktops and laptops. It is not built for phones or TVs yet. More settings are in the Variables tab; add them in the app settings.
