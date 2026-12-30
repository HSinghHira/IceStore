---
site: https://github.com/laith-droid/spyglass-for-jellyfin
source: https://github.com/laith-droid/spyglass-for-jellyfin
screenshots: [Setup wizard, Quarters storage budget]
keywords: [Jellyfin, requests, Radarr, Sonarr, Jellyseerr, Overseerr, arr, quotas]
---

# Spyglass

Spyglass lets the friends on your Jellyfin server ask for films and shows themselves. Each person gets a storage budget in gigabytes, requests are sized before they are made and download into a guest folder, and space comes back as soon as they remove something. You only step in when someone asks for more.

## Features

- A storage budget per guest, checked before each request
- Requests go to Radarr and Sonarr, one season at a time for shows
- Guest downloads live in their own folder, away from your library
- Promote a guest's title into your main library without downloading it again
- A help desk for missing subtitles or the wrong language
- Installs on phones from the browser, with notifications over HTTPS

## How to use

1. Open the app's logs in ZimaOS and copy the setup code.
2. Open http://[ZIMAOS-IP-ADDRESS]:8593 and type the setup code.
3. Connect Jellyfin, Radarr and Sonarr and pick the guest folders.
4. Sign in with your Jellyfin account and give people space on the Bridge.

## Before you install

First add a guest root folder in Radarr and Sonarr, such as /data/guest/movies and /data/guest/tv, and add them to Jellyfin as their own libraries. Phones only install the web app and allow notifications over HTTPS, so use a reverse proxy or Tailscale for that.
