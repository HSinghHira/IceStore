---
site: https://www.xnview.com/en/xnviewmp/
source: https://github.com/jlesage/docker-xnview-mp
keywords: [xnview, photo viewer, image browser, image converter, batch rename, metadata]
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

# XnView MP

XnView MP is a photo viewer, browser and converter. It opens more than 500 image formats, shows folders as thumbnails, edits metadata and converts or renames many pictures at once. This app runs it on your home server and shows it in a browser tab.

## Features

- Opens more than 500 picture formats
- Thumbnail browser for your folders
- Batch convert, resize and rename
- Edit EXIF, IPTC and XMP metadata
- Find duplicate pictures
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8127 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Browse /storage to see your pictures.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8127` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. Your /DATA folder is shared with the app as /storage.
