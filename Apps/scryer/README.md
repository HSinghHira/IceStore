---
source: https://github.com/scryer-media/scryer
screenshots: [Movies library]
keywords: [media manager, Sonarr, Radarr, Bazarr, anime, movies, TV series, arr]
variables:
  - name: SCRYER_ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The first admin password. Made on first start when empty.
  - name: SCRYER_PUBLIC_URL
    group: Network
    default: ""
    description: >-
      The address people use, like https://scryer.example.com
      behind a reverse proxy.
---

# Scryer

Scryer is a media manager for movies, TV series and anime in one fast program. It watches your libraries and wanted titles, searches your indexers, picks releases by your quality rules, sends them to your download client, imports and renames the files for your media server, finds missing subtitles and suggests new titles. It understands anime numbering from AniDB, AniList and MyAnimeList.

## Features

- Movies, series and anime in one app
- Indexer search with quality profiles and rules
- Hands downloads to your client, then imports and renames them
- Finds and syncs missing subtitles
- Anime support with AniDB, AniList and MAL data
- Discover new titles from trends and your library

## How to use

1. Open the app log and find the CREDENTIALS box with the admin password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8692, sign in as admin and choose a new password.
3. Add your libraries under /media, your indexers and your download client.

## Before you install

Scryer makes the first admin password on its first start. It is in the CREDENTIALS box in the app log. Scryer asks you to change it when you sign in. Your folder /DATA/Media shows up as /media inside Scryer. More settings are in the Variables tab; add them in the app settings.
