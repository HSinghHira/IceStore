---
site: https://dupeguru.voltaicideas.net/
source: https://github.com/jlesage/docker-dupeguru
keywords: [dupeguru, duplicate files, duplicates, music, photos, cleanup]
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

# dupeGuru

dupeGuru finds duplicate files. It compares names and contents with fuzzy matching, and has special modes for music (by tags) and pictures (by how they look). This app runs it on your home server and shows it in a browser tab.

## Features

- Fuzzy matching of file names
- Music mode that reads tags
- Picture mode that compares images
- Move copy or delete duplicates
- Results you can filter and sort
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8105 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add folders under /storage (your /DATA folder) and scan. Check the results before you delete anything.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the username and password. Open https://[ZIMAOS-IP-ADDRESS]:8105 and accept the browser's warning about the self-signed certificate. Plain http does not work. Your whole /DATA folder is shared with the app as /storage, and it can delete files there.
