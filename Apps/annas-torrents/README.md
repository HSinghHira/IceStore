---
site: https://annas-archive.pk
source: https://github.com/worph/annas-torrents-webui
keywords: [torrents, seeding, ebooks, archive, books, Anna's Archive]
screenshots: [Dashboard]
variables:
  - name: TORRENT_BACKEND
    group: Torrent client
    default: "libtorrent"
    description: >-
      libtorrent uses the client built into the app. Set to qbittorrent to seed with your own qBittorrent instead.
  - name: QBIT_URL
    group: Torrent client
    default: "http://host.docker.internal:8080"
    description: >-
      The address of your qBittorrent web page, like http://192.168.1.20:6805. Only used with TORRENT_BACKEND=qbittorrent.
  - name: QBIT_USER
    group: Torrent client
    default: "admin"
    description: >-
      Your qBittorrent user name.
  - name: QBIT_PASS
    group: Torrent client
    default: ""
    description: >-
      Your qBittorrent password. It is never saved by the app, so keep it here.
  - name: QBIT_CATEGORY
    group: Torrent client
    default: "Anna's Archive Torrents"
    description: >-
      The qBittorrent category the app adds its torrents to and reads them from.
  - name: QBIT_SAVE_PATH
    group: Torrent client
    default: ""
    description: >-
      Where qBittorrent saves the files, as qBittorrent sees the folder. Blank uses qBittorrent's own default.
  - name: STORAGE_PATHS
    group: Storage
    default: ""
    description: >-
      More folders the app may save to, separated by commas, like /data/content,/extra. With the built-in client, add each folder as a volume too.
  - name: CONTENT_CHOWN
    group: Storage
    default: "1"
    description: >-
      Set to 0 to skip fixing the owner of every downloaded file on start. This makes restarts faster when you seed many terabytes.
  - name: PUBLIC_URL
    group: Sharing
    default: ""
    description: >-
      The address people use to reach the app, like http://192.168.1.20:7265 or your own domain. Turns on share links to a read-only /view page.
  - name: TRUST_PROXY_HEADERS
    group: Sharing
    default: ""
    description: >-
      Set to 1 only when a reverse proxy sits in front of the app, so it sees each visitor's real address.
---

# Anna's Torrents

Anna's Torrents is a dashboard for seeding Anna's Archive, the largest open library. Pick how much disk space you want to give, and it picks the torrents that need seeders most, downloads them and keeps sharing them, with live charts of what you are giving back.

## Features

- Choose how many terabytes to give, and it picks the torrents for you
- Live upload, download, disk and peer numbers
- See how much of the archive you help keep online
- Built-in BitTorrent client, or use your own qBittorrent
- A read-only page you can share to show your contribution
- Safe clean-up when you need the space back

## How to use

1. Copy the API token from the app's logs, in the box marked CREDENTIALS.
2. Open `http://[ZIMAOS-IP-ADDRESS]:7265`, go to Settings and paste the token.
3. Set Content to add (in TB) and press Start contributing.

## Before you install

Nothing needs to be set first. On first start the app makes its own API token, which unlocks the control panel; it is printed in the app's logs, in the box marked CREDENTIALS, and saved in `/DATA/AppData/annas-torrents/data/.api_token`. The torrents and their files are kept in `/DATA/AppData/annas-torrents/data/content` and grow to the size you choose, so put the app on a disk with room. Forward port 7266 (TCP and UDP) on your router so other people can download from you. To seed with your own qBittorrent instead of the built-in client, add the settings from the Variables tab in the app settings. The app is ready about a minute after it starts.
