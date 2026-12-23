---
site: https://github.com/Antemeri/nozcast
source: https://github.com/Antemeri/nozcast
screenshots: [Home, Podcast page, Player, Library]
keywords: [podcasts, podcast player, rss, audio, downloads, Audiobookshelf, Pocket Casts]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: NOZCAST_REFRESH_INTERVAL
    group: Feeds
    default: "1h"
    description: >-
      How often feeds are checked, 5 minutes at least.
  - name: NOZCAST_MIN_FREE_GB
    group: Downloads
    default: "10"
    description: >-
      Downloads pause below this much free space.
  - name: NOZCAST_AUTO_DELETE
    group: Downloads
    default: "false"
    description: >-
      true lets podcasts that ask for it keep only their newest episodes.
  - name: NOZCAST_BACKUP_KEEP
    group: Backups
    default: "7"
    description: >-
      Daily database backups kept. 0 turns them off.
  - name: NOZCAST_EXPLORE_COUNTRIES
    group: Explore
    default: "fr"
    description: >-
      Countries of the charts on the Explore page, comma separated, like
      us,gb.
  - name: NOZCAST_FEED_ALERT_DAYS
    group: Feeds
    default: "3"
    description: >-
      Days a feed must fail before it is reported.
  - name: NOZCAST_NOTIFY_URL
    group: Feeds
    default: ""
    description: >-
      An address (like ntfy) that gets a message when a feed is lost.
  - name: NOZCAST_PODCASTINDEX_KEY
    group: Explore
    default: ""
    description: >-
      Podcast Index API key, to search it too.
  - name: NOZCAST_PODCASTINDEX_SECRET
    group: Explore
    default: ""
    description: >-
      Podcast Index API secret.
  - name: NOZCAST_TRUSTED_PROXIES
    group: Web
    default: ""
    description: >-
      Proxy IPs or ranges trusted for X-Forwarded-For.
  - name: NOZCAST_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
---

# Nozcast

Nozcast follows your podcasts, downloads new episodes to your server, and plays them in the browser or its Android app. Each person in the house gets their own progress, queue and favourites.

## Features

- Follow podcasts and download new episodes
- Play in the browser or the Android app
- Resume where you stopped, on any device
- Queues, playlists, folders and favourites
- Several accounts with their own progress
- Find new shows in charts and search

## How to use

1. Open Nozcast from the your dashboard.
2. Make the admin account on the first page.
3. Search for a podcast and follow it.

## Before you install

Put your ZimaOS IP address in `NOZCAST_PUBLIC_URL` first. Episodes go to `/DATA/Media/Podcasts`. Make the admin account on the first page right after the install.
