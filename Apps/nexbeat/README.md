---
source: https://github.com/DerKezorm/nexbeat
screenshots: [Discover, Artist, Requests]
keywords: [music, Lidarr, requests, discovery, Overseerr, Jellyseerr, artists, albums]
variables:
  - name: NEXBEAT_COOKIE_SECURE
    group: Network
    default: "auto"
    description: >-
      auto marks the cookie Secure over https. Use on only behind
      an https proxy.
  - name: FORWARDED_ALLOW_IPS
    group: Network
    default: ""
    description: >-
      Your reverse proxy addresses, like 172.16.0.0/12.
---

# nexbeat

nexbeat is a music discovery and request app for Lidarr. A discover page suggests artists from your library and what each person likes, you can browse twenty main genres, and every artist page shows albums you can ask for. Requests go to Lidarr, with limits per person and email invitations.

## Features

- Artist suggestions from your library
- Browse by genre
- Album requests to Lidarr
- Accounts and invitations
- Request limits per day, week or month
- Email password reset

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8753 and make the first account. It becomes the admin.
2. Add your Lidarr address and API key in the settings.
3. Open Discover and request an album.

## Before you install

More settings are in the Variables tab; add them in the app settings.
