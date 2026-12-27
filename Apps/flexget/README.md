---
site: https://flexget.com
source: https://github.com/Flexget/Flexget
keywords: [automation, rss, torrent, usenet, downloader, series, trakt]
variables:
  - name: FG_WEBUI_PASSWORD
    group: Login
    default: ""
    description: >-
      The web UI password. Leave it out to use the one made on first
      start, shown in the CREDENTIALS box. FlexGet refuses weak passwords.
---

# FlexGet

FlexGet automates downloading. Describe in one YAML file what to watch, like RSS feeds, trackers, websites or your Trakt list, what to accept and where to send it, and FlexGet runs the tasks on a schedule, passing torrents and NZBs to your download clients and sorting what arrives.

## Features

- Reads RSS feeds, websites, trackers, Trakt, IMDb lists and more
- Filters by series, movies, quality and your own rules
- Sends to Deluge, Transmission, qBittorrent, SABnzbd, NZBGet and others
- Renames and moves finished downloads
- Web UI with a config editor, history and task runs
- Hundreds of plugins

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open FlexGet from the your dashboard and sign in.
3. Edit config.yml in the Config page to add your tasks.
4. Run a task from Execute to try it.

## Before you install

FlexGet makes its web UI password on first start: open the app's logs and find the box marked CREDENTIALS. The username is `flexget`.
