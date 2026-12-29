---
site: https://freefilesync.org/
source: https://github.com/jlesage/docker-freefilesync
screenshots: [Compare, Synchronizing, Sync settings]
keywords: [freefilesync, sync, backup, mirror, folder compare, rsync]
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

# FreeFileSync

FreeFileSync compares and syncs folders. It shows what differs between two folders, then mirrors, copies or two-way syncs them, with versioning of changed files. This app runs it on your home server and shows it in a browser tab, and RealTimeSync can run jobs when files change.

## Features

- Compare two folders by date, size or content
- Mirror, update and two-way sync
- Keeps old versions of changed files
- Saves jobs to run again
- SFTP and FTP targets
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8136 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Your /DATA folder is under /storage. Pick two folders, compare, then sync.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8136` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. Your /DATA folder is shared with the app as /storage.
