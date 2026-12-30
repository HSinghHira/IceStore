---
source: https://github.com/mediux-team/aura
screenshots: [Dashboard, Collection, Collections]
keywords: [posters, artwork, MediUX, Plex, Jellyfin, Emby, backdrops, Kometa]
variables:
  - name: AURA_DISABLE_AUTH
    group: Sign-in
    default: "false"
    description: >-
      Set true only if you are locked out, to sign in without a
      password.
---

# aura

aura brings MediUX artwork to your media server. Browse your movies and shows, see the poster sets made for each one on MediUX, preview them, and apply a full set of posters, backdrops and title cards. Save the sets you like, and let aura update new seasons and episodes by itself.

## Features

- MediUX poster and backdrop sets
- Plex, Jellyfin and Emby
- Preview before you apply
- Saved sets with auto updates
- Title cards for episodes
- Sonarr webhook for new episodes

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8740.
2. Follow the onboarding to connect your media server and pick libraries.
3. Pick a movie or show and apply a set.

## Before you install

The /data/media folder must have the same path inside aura as inside your media server for some features to work. More settings are in the Variables tab; add them in the app settings.
