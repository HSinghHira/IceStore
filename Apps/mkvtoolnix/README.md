---
site: https://mkvtoolnix.download/
source: https://github.com/jlesage/docker-mkvtoolnix
keywords: [mkvtoolnix, mkv, matroska, video, subtitles, remux, audio tracks]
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

# MKVToolNix

MKVToolNix is a set of tools for Matroska (MKV) files. Add or remove audio and subtitle tracks, set default tracks and languages, join and split files and edit chapters, all without re-encoding. This app runs it on your home server and shows it in a browser tab.

## Features

- Add or remove audio and subtitle tracks
- Set track names languages and defaults
- Join and split files
- Chapter and header editors
- No re-encoding so it is fast
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8101 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add files from /storage (your /DATA/Media folder), pick the tracks and start multiplexing.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the username and password. Open https://[ZIMAOS-IP-ADDRESS]:8101 and accept the browser's warning about the self-signed certificate. Plain http does not work.
