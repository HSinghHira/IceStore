---
site: https://casvt.github.io/Kapowarr/
source: https://github.com/Casvt/Kapowarr
keywords: [comics, comic books, downloader, library, Mylar]
screenshots: [Library, Volume, Manual search, Download queue]
services:
  - { name: Web App, path: /, icon: globe }
---

# Kapowarr

Kapowarr is the *arr app for comics. Add the volumes you want, and it finds the issues, downloads them, renames them and files them in your library, like Sonarr does for TV shows.

## Features

- Search and add comic volumes using Comic Vine data
- Downloads from GetComics, Mega, MediaFire, Pixeldrain and more
- Works with qBittorrent and other torrent clients
- Renames and sorts files, and converts between CBZ, CBR and more
- Keeps watching for new issues of the volumes you follow

## How to use

1. Open Kapowarr. Under Settings, add your Comic Vine API key.
2. Add a root folder under /DATA, like /DATA/Media/Comics.
3. Search for a volume, add it, and let Kapowarr get the issues.

## Before you install

Kapowarr has no password until you set one: open http://[ZIMAOS-IP-ADDRESS]:7012 and set it under Settings, General if other people use your network. It needs a free Comic Vine API key (comicvine.gamespot.com) to find volumes. All its settings (download clients, naming, the password, the URL base) are on its Settings pages, not variables. Your ZimaOS storage is shared at /DATA, so a library at /DATA/Media/Comics can be read by Kavita too.
