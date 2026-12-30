---
site: https://nielix.net
source: https://github.com/TheMSN/nielix-apps
screenshots: [Film page, Libraries]
keywords: [media server, movies, TV shows, music, photos, live TV, Plex, Jellyfin, DLNA]
variables:
  - name: NIELIX_ADVERTISE_ADDR
    group: Network
    default: ""
    description: >-
      The address apps should use to reach the server if they can
      not find it.
---

# Nielix

Nielix is a media server for the films, series, music and photos on your own hardware, with live TV too. It plays in the browser and in its apps for Android and Android TV, which find the server on your network by themselves. The server is free to use, and some extra features are part of Nielix Premium.

## Features

- Films, series, music, photos and live TV in one place
- Web player and apps for Android and Android TV
- Users, profiles, guest access and roles
- Download for offline viewing, lists and favorites
- Duplicate finder, collections and metadata tools
- DLNA and Jellyfin-compatible discovery

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8610/admin/ in your browser.
2. Follow the setup to create the admin account.
3. Add a library under Libraries and pick a folder in /media.
4. Open the web player or install the Android app.

## Before you install

Nielix uses the host network so phones and TVs can find it. It also uses ports 7421, 7359 and 8200 on your ZimaOS. Port 7359 is the same one Jellyfin uses. Your media folder /DATA/Media appears as /media inside Nielix, read only. More settings are in the Variables tab; add them in the app settings.
