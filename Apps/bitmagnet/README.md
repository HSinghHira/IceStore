---
site: https://bitmagnet.io/
source: https://github.com/bitmagnet-io/bitmagnet
screenshots: [Torrents, Queues, Metrics]
keywords: [torrent, DHT, BitTorrent, indexer, search, Torznab, Prowlarr, Jackett]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: TMDB_API_KEY
    group: Classifier
    default: ""
    description: >-
      Your own TMDB key for better movie and TV matching.
  - name: TMDB_ENABLED
    group: Classifier
    default: "true"
    description: >-
      Set to false to stop looking up titles on TMDB.
  - name: DHT_CRAWLER_SCALING_FACTOR
    group: Crawler
    default: "10"
    description: >-
      How hard the crawler works. Lower it if your network struggles.
  - name: LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much is written to the log.
---

# bitmagnet

bitmagnet crawls the BitTorrent DHT network and builds a searchable index of the torrents it finds, sorted into movies, TV, music, books and more. Search it in the web page, or add it to Sonarr, Radarr or Prowlarr as a Torznab indexer. PostgreSQL and the crawler run inside this one app.

## Features

- Finds torrents from the DHT, no trackers needed
- Sorts content into movies, TV, music, books and software
- Web search with filters
- Torznab feed for Sonarr, Radarr and Prowlarr
- GraphQL API

## How to use

1. Start the app and give it some time to find torrents.
2. Open the web page and search.
3. Add http://[ZIMAOS-IP-ADDRESS]:7814/torznab to Prowlarr as a Torznab indexer.

## Before you install

bitmagnet has no sign-in: anyone who can reach port 7814 can search it. The crawler talks to many peers on the internet; upstream suggests running it behind a VPN. Content found on the DHT may be copyrighted; you are responsible for what you download.
