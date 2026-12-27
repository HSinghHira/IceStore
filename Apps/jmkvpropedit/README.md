---
site: https://github.com/BrunoReX/jmkvpropedit
source: https://github.com/jlesage/docker-jmkvpropedit
keywords: [jmkvpropedit, mkvpropedit, mkv, matroska, batch, subtitles]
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

# JMkvpropedit

JMkvpropedit is a batch GUI for mkvpropedit. It changes properties of many Matroska (MKV) files at once without remuxing: track names and languages, default and forced flags, titles, chapters and tags. This app runs it on your home server and shows it in a browser tab.

## Features

- Edits many MKV files at once
- Track names, languages and flags
- Titles, chapters and tags
- No remux, so it is fast
- Built on MKVToolNix
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8134 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add MKV files from /storage (your /DATA/Media folder), set the options and process.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8134` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. Your /DATA/Media folder is shared with the app as /storage.
