---
site: https://www.filecxx.com/
source: https://github.com/jlesage/docker-file-centipede
keywords: [file centipede, download manager, uploads, torrent, ftp, downloads]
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

# File Centipede

File Centipede is an upload and download manager. It handles HTTP, FTP, BitTorrent, magnet links, WebDAV and more, splits big files into parts for speed, and can resume. This app runs it on your home server and shows it in a browser tab.

## Features

- HTTP, FTP, SFTP and WebDAV
- BitTorrent and magnet links
- Many connections per file
- Pause and resume
- Browser cookie and header support
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8139 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add a link. Finished files land in /DATA/Downloads.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8139` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
