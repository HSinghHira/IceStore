---
source: https://github.com/JaiMistry/autothrottle
screenshots: [Dashboard, Configuration]
keywords: [throttle, bandwidth, qBittorrent, Plex, Jellyfin, Transmission, streaming, speed limit]
variables:
  - name: AUTH_USERNAME
    group: Sign-in
    default: ""
    description: >-
      A sign-in name set here instead of on the page. Set with
      AUTH_PASSWORD.
  - name: AUTH_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The sign-in password, set with AUTH_USERNAME.
  - name: TRUSTED_PROXIES
    group: Network
    default: ""
    description: >-
      Your reverse proxy's address, like 172.18.0.0/16.
---

# AutoThrottle

AutoThrottle watches your media server and slows down your download clients while someone is streaming, so playback stays smooth, then puts the speed back when they stop. Set rules for how much to throttle, per stream or for remote viewers, and see a history of what it did.

## Features

- Plex, Jellyfin and Emby playback
- qBittorrent, Transmission and Deluge
- Throttle rules per stream
- Local and remote viewer rules
- History
- Sign-in

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8774 and make your account.
2. Connect your media server and download client.
3. Set how much to throttle while people watch.

## Before you install

More settings are in the Variables tab; add them in the app settings.
