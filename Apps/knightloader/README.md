---
site: https://junkerderprovinz.github.io/knightloader/
source: https://github.com/junkerderprovinz/knightloader
screenshots: [Overview, Downloads, Link collector, Accounts]
keywords: [download manager, downloader, debrid, file hosts, torrent, usenet, yt-dlp, Click'n'Load, JDownloader, pyLoad]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: KL_BASE_PATH
    group: Server
    default: ""
    description: >-
      The path KnightLoader is served under behind a reverse proxy, like /kl
      for https://example.com/kl/. Leave it out to serve it at the root.
  - name: KL_CNL
    group: Server
    default: ""
    description: >-
      Port for the Click'n'Load listener inside the container, usually 9666.
      Leave it out and the container does not open it; 0 turns it off.
  - name: KL_QBITTORRENT
    group: Torrents
    default: "1"
    description: >-
      KnightLoader fetches qBittorrent and runs it in the background for
      torrents. Set to 0 to turn that off; torrents then fail.
  - name: KL_TORBOX
    group: Debrid services
    default: ""
    description: >-
      Your TorBox API key. The Accounts page is the better place: it stores
      the key encrypted and needs no restart.
  - name: KL_ALLDEBRID
    group: Debrid services
    default: ""
    description: >-
      Your AllDebrid API key. The Accounts page is the better place.
  - name: KL_REALDEBRID
    group: Debrid services
    default: ""
    description: >-
      Your Real-Debrid API token. The Accounts page is the better place.
  - name: KL_DEBRIDLINK
    group: Debrid services
    default: ""
    description: >-
      Your Debrid-Link API key. The Accounts page is the better place.
  - name: KL_PREMIUMIZE
    group: Debrid services
    default: ""
    description: >-
      Your Premiumize.me API key. The Accounts page is the better place.
  - name: KL_OFFCLOUD
    group: Debrid services
    default: ""
    description: >-
      Your Offcloud API key. The Accounts page is the better place.
---

# KnightLoader

KnightLoader is a modern download manager that runs on your server. Hoster links go through your debrid service, torrents through its own qBittorrent, .nzb files to your Usenet servers and videos to yt-dlp, all from one web page.

## Features

- File hosts, debrid services, torrents, Usenet, videos and streams
- A link collector that checks every link before it downloads
- Packagizer rules that sort links into packages and folders
- Click'n'Load, a browser extension, an Android app and a bookmarklet
- Unpacks archives and checks checksums when a download finishes
- Sonarr and Radarr see it as qBittorrent or SABnzbd
- Pairs with your phone and other instances with twelve words, no port forward
- Takes over accounts, rules and the download list from JDownloader

## How to use

1. Open KnightLoader from your dashboard.
2. Set a password under Settings, then Security.
3. Add your debrid or hoster accounts under Accounts.
4. Paste links and start the downloads. Finished files land in `/DATA/Downloads/knightloader`.

## Before you install

**KnightLoader has no password at first.** Anyone who can reach `http://[ZIMAOS-IP-ADDRESS]:7447` can use it until you set one under Settings, Security, so do that right after installing. The password also encrypts the data folder and locks backups. Finished downloads are saved to `/DATA/Downloads/knightloader`; change that volume before you install to save them elsewhere. Port 7447 is published on TCP for the web page and on UDP for direct pairing with the phone app, the browser extension and other instances; pairing also works through upstream's relay without opening any port. Accounts, rules and every other setting live on the Settings and Accounts pages and are kept in `/DATA/AppData/knightloader/data`. The few optional settings that are variables are in the Variables tab. The app is ready about 20 seconds after it starts.
