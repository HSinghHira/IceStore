---
site: https://github.com/yaser01/mkv-muxing-batch-gui
source: https://github.com/jlesage/docker-mkv-muxing-batch-gui
keywords: [mkv, muxing, batch, subtitles, mkvmerge, matroska]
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
      The password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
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

# MKV Muxing Batch GUI

MKV Muxing Batch GUI adds or removes subtitles, audio tracks, chapters and attachments for many MKV files at once, using MKVToolNix underneath. Good for adding subtitles to a whole season in one go. This app runs it on your home server and shows it in a browser tab.

## Features

- Batch mux many MKV files
- Add or remove subtitles and audio
- Chapters and attachments
- Matches files by name
- Built on MKVToolNix
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8143 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Pick videos and subtitle files from /storage (your /DATA/Media folder) and start.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8143` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. Your /DATA/Media folder is shared with the app as /storage.
