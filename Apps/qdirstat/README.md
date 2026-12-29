---
site: https://github.com/shundhammer/qdirstat
source: https://github.com/linuxserver/docker-qdirstat
screenshots: [Tree map, File types, Details]
keywords: [qdirstat, disk usage, storage, treemap, cleanup]
variables:
  - name: CUSTOM_USER
    group: Login
    default: "zima"
    description: >-
      The username for the web desktop.
  - name: PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start, shown
      in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
---

# QDirStat

QDirStat shows what takes up space on your disks as a tree and a treemap, so you can find large files and folders and clean them up. This app runs the desktop version of QDirStat on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Tree and treemap of disk usage
- Find big and old files fast
- Look at your whole ZimaOS storage
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7685 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Use QDirStat in the browser tab.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7685` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
