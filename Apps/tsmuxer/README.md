---
site: https://github.com/justdan96/tsMuxer
source: https://github.com/jlesage/docker-tsmuxer
keywords: [tsmuxer, blu-ray, m2ts, transport stream, remux, avchd]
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

# tsMuxeR

tsMuxeR is a transport stream muxer. It remuxes video, audio and subtitle tracks into TS and M2TS files, Blu-ray folders and ISO images, and AVCHD discs, without re-encoding. This app runs it on your home server and shows it in a browser tab.

## Features

- Remux to TS M2TS Blu-ray and AVCHD
- Blu-ray ISO images
- Keeps tracks without re-encoding
- Chapters and subtitles
- Fast
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8106 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add files from /storage (your /DATA/Media folder), pick an output type and start muxing.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the username and password. Open https://[ZIMAOS-IP-ADDRESS]:8106 and accept the browser's warning about the self-signed certificate. Plain http does not work.
