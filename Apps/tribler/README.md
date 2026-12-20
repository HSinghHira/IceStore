---
site: https://www.tribler.org
source: https://github.com/Tribler/tribler
keywords: [torrents, torrent client, bittorrent, privacy, anonymity]
screenshots: [Downloads, Add a torrent]
services:
  - { name: Web UI, path: /ui/, icon: globe }
  - { name: API docs, path: /docs, icon: file-code }
---

# Tribler

Tribler is a BitTorrent client that hides who you are. Downloads go through other Tribler users, like Tor, so peers can't see your address, and you can search for torrents right in the app without a website. This version runs on your server and you use it from the browser.

## Features

- Anonymous downloads through 1 to 3 hops of other Tribler users
- Search for torrents inside the app, with no tracker website
- Add torrents from a file, a magnet link or a web address
- Watch videos while they download
- Speed limits, watch folder and RSS feeds

## How to use

1. Copy the URL from the app's logs, in the box marked CREDENTIALS, and open it. It looks like `http://[ZIMAOS-IP-ADDRESS]:7268/ui/#/downloads/all?key=...`
2. Search for something, or press Add torrent and paste a magnet link.
3. Finished files are in your Downloads folder.

## Before you install

Nothing needs to be set first. Tribler's web page only opens with its API key. The app makes a random key on first start, saves it in `/DATA/AppData/tribler/state/.api_key` and prints the full address with the key in the app's logs, in the box marked CREDENTIALS. Open that address once and the page remembers the key. Downloads are saved in `/DATA/Downloads`. Other settings, like speed limits and how many hops to use, are on Tribler's own Settings page. Tribler only runs on Intel and AMD (x86) machines. The app is ready about a minute after it starts.
