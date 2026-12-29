---
site: https://www.freac.org/
source: https://github.com/jlesage/docker-freac
screenshots: [Main window]
keywords: [freac, audio converter, cd ripper, flac, mp3, opus]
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

# fre:ac

fre:ac is a free audio converter and CD ripper. It converts between MP3, AAC, FLAC, Opus, Vorbis and more, reads CDs with track names from online databases and keeps your tags. This app runs it on your home server and shows it in a browser tab.

## Features

- Converts MP3, M4A, FLAC, Opus, Vorbis and WAV
- Rips audio CDs
- Track names from CDDB
- Keeps tags and folder layout
- Many files at once
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8130 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add files from /storage (your /DATA/Media folder), pick a format and start.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8130` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. Your /DATA/Media folder is shared with the app as /storage.
