---
site: https://avidemux.sourceforge.net/
source: https://github.com/jlesage/docker-avidemux
keywords: [avidemux, video editor, cut, video converter, filters, encode]
variables:
  - name: WEB_AUTHENTICATION_USERNAME
    group: Login
    default: "zima"
    description: >-
      The username for the web GUI.
  - name: WEB_AUTHENTICATION_PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first
      start, shown in the CREDENTIALS box.
  - name: DARK_MODE
    group: Desktop
    default: "0"
    description: >-
      Set to 1 for dark mode.
  - name: DISPLAY_WIDTH
    group: Desktop
    default: "1920"
    description: >-
      Width of the desktop in pixels.
  - name: DISPLAY_HEIGHT
    group: Desktop
    default: "1080"
    description: >-
      Height of the desktop in pixels.
  - name: KEEP_APP_RUNNING
    group: Desktop
    default: "0"
    description: >-
      Set to 1 to start the app again if it closes.
---

# Avidemux

Avidemux is a free video editor for simple cutting, filtering and encoding. Trim adverts, join clips, resize or crop and convert to another format, with job queues for many files. This app runs it on your home server and shows it in a browser tab.

## Features

- Cut and join videos without re-encoding
- Filters for crop resize and denoise
- Many codecs and containers
- Job queue and scripting
- Simple and quick
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8103 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Open a video from /storage (your /DATA/Media folder), cut or filter it and save.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the username and password. Open https://[ZIMAOS-IP-ADDRESS]:8103 and accept the browser's warning about the self-signed certificate. Plain http does not work.
