---
site: https://wulfftech.github.io/wondarr/
source: https://github.com/wulfftech/wondarr
screenshots: [Library, Song page, Add songs, Activity]
keywords: [music, songs, Soulseek, Lidarr, arr, YouTube Music, Plex, Navidrome]
---

# Wondarr

Wondarr fetches the songs you ask for one at a time. It searches Soulseek, YouTube Music, torrents and usenet, checks each file is the right recording with an audio fingerprint, and files it into your music library in the layout you pick, ready for Plex, Jellyfin or Navidrome.

## Features

- Add single songs or paste a whole list
- Soulseek built in (slskd), plus YouTube Music, torrent and usenet sources
- Fingerprint check with AcoustID so the right recording lands
- Quality profiles, cutoffs and upgrades like the other arr apps
- Library layouts for Plexamp and others, with reference libraries to skip songs you have
- Links to Plex, Jellyfin and Navidrome libraries

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8589/login in your browser and make your login.
2. In Settings, Soulseek, type a Soulseek user name and password made just for Wondarr.
3. In Settings, Library, set the Music library to a folder such as /data/Media/Music.
4. Open Add songs, type an artist and title and click Add.

## Before you install

Your whole /DATA folder is shared with Wondarr as /data, so /DATA/Media/Music is /data/Media/Music inside the app. On your home network Wondarr lets you in without the login.
