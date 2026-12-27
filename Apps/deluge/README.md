---
site: https://deluge-torrent.org
source: https://github.com/deluge-torrent/deluge
keywords: [torrent, bittorrent, downloader, magnet, sonarr, radarr, arr]
---

# Deluge

Deluge is a light, full-featured BitTorrent client. Add torrents and magnet links in its web interface, set speed limits and queues, and let Sonarr and Radarr send downloads to it. Plugins add labels, scheduling, auto-adding from a watch folder and more.

## Features

- Torrents and magnet links with queueing and per-torrent settings
- Speed limits, a scheduler and bandwidth controls
- Encryption, DHT, peer exchange and local peer discovery
- Plugins for labels, auto-add from a folder, notifications and more
- Works with Sonarr, Radarr and Lidarr as a download client

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open Deluge from the your dashboard and sign in with that password.
3. Click Connect to join the Deluge daemon, then add a torrent.
4. Change the password in Preferences, Interface.

## Before you install

Deluge makes its web password on first start: open the app's logs and find the box marked CREDENTIALS (also saved in `/DATA/AppData/deluge/config/.icestore-password`). Downloads go to `/DATA/Downloads` and peers connect on port 7628.
