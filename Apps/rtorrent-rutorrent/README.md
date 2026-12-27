---
site: https://github.com/crazy-max/docker-rtorrent-rutorrent
source: https://github.com/crazy-max/docker-rtorrent-rutorrent
keywords: [rtorrent, rutorrent, torrents, bittorrent, downloads, seedbox]
variables:
  - name: RU_REMOVE_CORE_PLUGINS
    group: ruTorrent
    default: ""
    description: >-
      Core plugins to turn off, separated by commas.
  - name: RT_LOG_LEVEL
    group: rTorrent
    default: "info"
    description: >-
      How much rTorrent logs.
---

# rTorrent and ruTorrent

rTorrent is a fast, light BitTorrent client and ruTorrent is its web front end, with plugins for RSS, labels, ratio rules, file browsing and more.

## Features

- Light and fast rTorrent
- ruTorrent web page with many plugins
- RSS feeds and download rules
- Labels ratios and schedules
- XMLRPC for Sonarr Radarr and Flood

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7988.
2. Add torrents, or set up RSS feeds under the RSS plugin.
3. Finished files go to your /DATA/Downloads folder.

## Before you install

Start the installation. It is ready in about ten seconds. The page has no login. To add one, put an htpasswd file named rutorrent.htpasswd in /DATA/AppData/rtorrent-rutorrent/passwd. Forward port 7989 on your router for better speeds.
