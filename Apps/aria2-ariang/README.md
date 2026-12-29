---
site: https://ariang.mayswind.net/
source: https://github.com/hurlenko/aria2-ariang-docker
screenshots: [Downloads, Task details]
keywords: [aria2, ariang, download manager, bittorrent, downloads, magnet]
variables:
  - name: BASIC_AUTH_USERNAME
    group: Login
    default: "zima"
    description: >-
      The username for the web page.
  - name: BASIC_AUTH_PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
  - name: RPC_SECRET
    group: Login
    default: ""
    description: >-
      aria2's RPC secret. Leave it out to use the one made on first
      start.
---

# Aria2 with AriaNg

aria2 is a fast download tool for HTTP, FTP, BitTorrent and Metalink, and AriaNg is a modern web page for it. Add links and torrents, watch progress and change settings from your browser.

## Features

- HTTP, FTP, BitTorrent and magnet links
- Many connections per download
- Modern AriaNg web page
- Pause, resume and limits
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8229 and sign in.
3. Add a link or torrent. Files land in /DATA/Downloads.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the login. Downloads go to /DATA/Downloads.
