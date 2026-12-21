---
source: https://github.com/Listenarrs/Listenarr
keywords: [audiobooks, arr, downloader, library, Audible]
screenshots: [Audiobooks, Search, Wanted]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LISTENARR_PUBLIC_URL
    group: Server
    default: ""
    description: >-
      The address people use to reach Listenarr, like
      http://[ZIMAOS-IP-ADDRESS]:7033 or your own domain. Used by the
      Discord bot.
  - name: UMASK
    group: Server
    default: "022"
    description: >-
      File permission mask for new files and folders.
  - name: LISTENARR_LOG_LEVEL
    group: Logs
    default: "Information"
    description: >-
      How much Listenarr logs: Verbose, Debug, Information, Warning, Error
      or Fatal. Set here, it wins over the config file.
---

# Listenarr

Listenarr is the *arr app for audiobooks. It searches your torrent and Usenet indexers, sends releases to your download client and files the finished audiobooks with metadata from Audible. It is still beta software.

## Features

- Search many torrent and NZB indexers at once
- Works with qBittorrent, Transmission, SABnzbd and NZBGet
- Rich metadata from Audible and Amazon
- Wanted list with automatic searches and live download progress
- Custom file naming, MP3, M4B, FLAC, OPUS and more

## How to use

1. Open Listenarr and turn on sign-in under Settings.
2. Add your indexers and download client in Settings.
3. Set your audiobook folder under /DATA.
4. Search for an audiobook and add it to your library.

## Before you install

Nothing needs setting first. Listenarr has no password until you turn authentication on: open http://[ZIMAOS-IP-ADDRESS]:7033 and do that under Settings if other people use your network. Upstream calls it beta software and has no stable release yet, so this app follows its canary builds; keep backups of the app's config folder. Your ZimaOS storage is shared at /DATA, so a library at /DATA/Media/Audiobooks can be read by Audiobookshelf too. Indexers, download clients and the Discord bot are set up on Listenarr's Settings pages; the few variables are in the Variables tab.
