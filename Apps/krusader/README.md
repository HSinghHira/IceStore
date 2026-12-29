---
site: https://krusader.org/
source: https://github.com/jlesage/docker-krusader
screenshots: [Two panels]
keywords: [krusader, file manager, two panel, commander, sync folders, archives]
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

# Krusader

Krusader is a two-panel file manager from KDE. It copies, moves and compares folders, opens archives like folders, syncs directories and connects to FTP, SFTP and SMB shares. This app runs it on your home server and shows it in a browser tab.

## Features

- Two side-by-side panels
- Opens zip, tar, rar and 7z archives
- Compare and sync folders
- Search by name, size, date or content
- FTP, SFTP and SMB connections
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8128 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Your /DATA folder is under /storage. Work in the two panels.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8128` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. Your /DATA folder is shared with the app as /storage.
