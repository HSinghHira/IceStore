---
site: https://www.makemkv.com/
source: https://github.com/jlesage/docker-makemkv
keywords: [makemkv, blu-ray, dvd, rip, mkv, disc backup]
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

# MakeMKV

MakeMKV converts the video on your DVDs and Blu-ray discs into MKV files, keeping every video, audio and subtitle track with chapters and metadata. It reads disc drives and ISO images. This app runs it on your home server and shows it in a browser tab.

## Features

- Rips DVDs and Blu-rays to MKV
- Keeps all tracks chapters and metadata
- Opens ISO images and disc folders
- No re-encoding
- Free beta key for Blu-ray while in beta
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8102 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Pick your disc drive or an ISO from /storage and rip it. MKV files go to /DATA/Media/MakeMKV.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the username and password. Open https://[ZIMAOS-IP-ADDRESS]:8102 and accept the browser's warning about the self-signed certificate. Plain http does not work. To read a disc, add your drive as a device in the app settings, like /dev/sr0 and /dev/sg0.
