---
site: https://www.kvibes.de/mediaelch/
source: https://github.com/linuxserver/docker-mediaelch
keywords: [mediaelch, kodi, nfo, scraper, media manager]
variables:
  - name: CUSTOM_USER
    group: Login
    default: "zima"
    description: >-
      The username for the web desktop.
  - name: PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start, shown
      in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
---

# MediaElch

MediaElch is a media manager for Kodi, Jellyfin and Emby that fetches posters and info for your films, TV shows and music and writes NFO files. This app runs the desktop version of MediaElch on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Scrapes info and artwork for films, shows and music
- Writes Kodi NFO files
- Works on the media on your ZimaOS storage
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7697 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Use MediaElch in the browser tab.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7697` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. The image is for amd64 (x86) machines only.
