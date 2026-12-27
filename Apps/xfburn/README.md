---
site: https://docs.xfce.org/apps/xfburn/start
source: https://github.com/jlesage/docker-xfburn
keywords: [xfburn, cd burner, dvd, iso, burning, optical drive]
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

# Xfburn

Xfburn is a simple disc burning program from Xfce. It burns data CDs and DVDs, audio CDs and ISO images, and blanks rewritable discs. This app runs it on your home server and shows it in a browser tab; the server needs an optical drive passed to the app.

## Features

- Burns data CDs and DVDs
- Audio CDs from music files
- Burns and makes ISO images
- Blanks rewritable discs
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8138 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Pick files from /storage (your /DATA folder) and burn. A drive must be added to the app as a device.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8138` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. Your /DATA folder is shared with the app as /storage.
