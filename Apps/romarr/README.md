---
source: https://github.com/BlizzHacker/romarr
screenshots: [Games, Interactive search, Plugins]
keywords: [roms, retro games, emulation, games library, usenet, torrents, sonarr, RomM]
---

# ROMarr

ROMarr does for games what Sonarr does for TV. Add the games you want for more than 80 consoles, computers and PC, and it searches your indexers, scores every release, sends the best one to your download client, checks the files against No-Intro and Redump lists and files them in your library.

## Features

- More than 80 platforms, from Atari and Game Boy to PlayStation and PC
- Interactive search that scores every release and shows why
- Imports checked against No-Intro and Redump, with a guard against bad archives
- Works with Prowlarr, qBittorrent, SABnzbd, NZBGet and Debrid services
- Exports for RomM, ES-DE, RetroPie, Batocera and Steam Deck
- Password sign-in, API keys and OIDC

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8564 in your browser.
2. Set a password when it asks.
3. Follow Settings, then Setup Guide, to add your indexers and download client.
4. Click Add New, search for a game and add it.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8564 right after installing and set a password. Until then, anyone on your network can set it. Your games go in /DATA/Media/Games, and ROMarr picks up finished downloads from /DATA/Downloads.
