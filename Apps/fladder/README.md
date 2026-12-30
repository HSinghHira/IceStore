---
site: https://donutware.github.io/Fladder/
source: https://github.com/DonutWare/Fladder
screenshots: [Home, Details, Player]
keywords: [Jellyfin, Jellyfin client, media player, movies, TV shows, streaming, Flutter]
variables:
  - name: SEERR_BASE_URL
    group: Requests
    default: ""
    description: >-
      Your Seerr address to request new titles.
---

# Fladder

Fladder is a simple and good-looking Jellyfin client built with Flutter. This app serves its web version from your server, so everyone at home can open it in a browser and watch the movies, shows and music on your Jellyfin server, with resume, next up and Seerr requests built in.

## Features

- A clean web player for your Jellyfin server
- Continue watching and next up rows
- Libraries, collections and favorites
- Several Jellyfin servers and users
- Request new titles through Seerr
- Apps for phones, tablets and computers too

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8664 in your browser.
2. Type your Jellyfin address, for example http://[ZIMAOS-IP-ADDRESS]:8096, and sign in with your Jellyfin account.

## Before you install

You need a Jellyfin server. Fladder only shows and plays what Jellyfin has. Set BASE_URL to your Jellyfin address before you install to skip typing it at sign-in. More settings are in the Variables tab; add them in the app settings.
