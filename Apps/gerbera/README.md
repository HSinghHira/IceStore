---
source: https://github.com/gerbera/gerbera
keywords: [dlna, upnp, media server, streaming, tv, Plex]
screenshots: [Media library, Settings]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: GERBERA_UI_USER
    group: Sign-in
    default: "admin"
    description: >-
      Web page user. Written into config.xml when it is made,
      on the first start.
  - name: GERBERA_UI_PASSWORD
    group: Sign-in
    default: "(made for you)"
    description: >-
      Web page password. Blank means one is made and printed
      in the log. Only used on the first start.
---

# Gerbera

Gerbera is a UPnP media server. It shares the music, videos and photos in /DATA/Media with smart TVs, game consoles, phones and media players on your home network, which find it on their own and can browse and play everything. It reads tags and cover art, watches the folder for new files, and has a web page to browse the library and change settings.

## Features

- Shares music, video and photos with DLNA/UPnP devices
- Found by TVs and players on their own
- Reads tags, cover art and photo data
- Watches /DATA/Media for new files
- Web page to browse and set up
- Signs in to the web page with a password

## How to use

1. Open the app and sign in with the user and password from the app log.
2. Wait for the first scan of /DATA/Media to finish.
3. On your TV or player, open the media or DLNA source named Gerbera.

## Before you install

Gerbera uses the host network so devices can find it. It listens on port 7221 for the web page and on 1900/udp for discovery.
