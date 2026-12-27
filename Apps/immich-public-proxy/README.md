---
site: https://github.com/alangrainger/immich-public-proxy
source: https://github.com/alangrainger/immich-public-proxy
screenshots: [Shared gallery]
keywords: [immich public proxy, immich, photo sharing, share links, gallery, albums]
variables:
  - name: PUBLIC_BASE_URL
    group: Server
    default: ""
    description: >-
      The public address of this app, if Immich's external domain is not
      set.
---

# Immich Public Proxy

Immich Public Proxy shares Immich photos and albums with people outside your network without exposing Immich itself. It shows only the photos in your shared links, in a gallery page, and passes nothing else through.

## Features

- Share Immich links without exposing Immich
- Gallery page with lightbox
- Password-protected shares
- Downloads of single photos or whole albums
- Video playback

## How to use

1. Set IMMICH_URL in the app settings.
2. In Immich, set the external domain to this app's address.
3. Share an album link. It opens here.

## Before you install

Before you install, set IMMICH_URL to your Immich address, like http://192.168.1.20:2283. To share outside your home, put this app behind a reverse proxy with your domain, and set that address as Immich's external domain.
