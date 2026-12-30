---
source: https://github.com/alien4u/travelarr
keywords: [Plex, travel, offline, sync, copy, movies, TV shows, Plex sync]
variables:
  - name: TRAVELARR_NAME
    group: Other
    default: ""
    description: >-
      What the page calls this server.
  - name: TRAVELARR_RESET_LOGIN
    group: Sign-in
    default: ""
    description: >-
      Set yes and restart if you forgot the password. Remove it
      afterwards.
  - name: TRAVELARR_LOG
    group: Other
    default: "INFO"
    description: >-
      DEBUG, INFO, WARNING or ERROR.
---

# travelarr

travelarr copies movies and TV shows from your home Plex server to this server, so you can take them on a trip and watch without streaming. Sign in with Plex, browse your watchlist and libraries, pick what you want, and travelarr copies it over in the same folder layout. It keeps a history and can clean up when you are back.

## Features

- Sign in with Plex
- Copy from watchlist and libraries
- Same folder layout as at home
- Copy queue and history
- Clean up local files
- Optional sign-in page

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8768 and sign in with Plex.
2. Pick movies or shows to copy.
3. Turn on sign-in under Settings, Authentication.

## Before you install

The page has no sign-in at first. Turn it on under Settings, Authentication. More settings are in the Variables tab; add them in the app settings.
