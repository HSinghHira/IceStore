---
site: https://github.com/0x90d/videoduplicatefinder
source: https://github.com/jlesage/docker-video-duplicate-finder
screenshots: [Scan results]
keywords: [video duplicate finder, duplicates, dedupe, videos, photos, cleanup]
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

# Video Duplicate Finder

Video Duplicate Finder finds duplicate videos and pictures by what they look like, not by file name. It spots copies with another size, format or bitrate, and shows them side by side so you can pick which to keep. This app runs it on your home server and shows it in a browser tab.

## Features

- Finds look-alike videos and pictures
- Works across sizes, formats and bitrates
- Side-by-side thumbnails
- Filters and auto-selection rules
- Move or delete duplicates
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8137 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add folders from /storage (your /DATA folder) and start a scan. Check the results before you delete anything.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8137` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. Your /DATA folder is shared with the app as /storage.
