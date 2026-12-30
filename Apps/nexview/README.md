---
site: https://github.com/DerKezorm/nexview
source: https://github.com/DerKezorm/nexview
screenshots: [Genres]
keywords: [requests, Overseerr, Jellyseerr, Radarr, Sonarr, movies, TV shows, TMDB]
variables:
  - name: NEXVIEW_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexview, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXVIEW_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXVIEW_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXVIEW_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexview

nexview is a media discovery and request dashboard for a household. Browse new releases from TMDB, see what is already in your library and hand requests to Radarr and Sonarr, with accounts, approvals, quotas and an age limit for each person.

## Features

- Browse new movies and shows from TMDB
- See what is already in your library
- Requests sent to Radarr and Sonarr
- Accounts with approvals and quotas
- An age limit for each person
- Genre tiles for kids

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8656 in your browser.
2. Follow the setup and make your account. The first account runs the server.

## Before you install

Make your account right after the install. Until then anyone on your network who opens the page could make it. Back up the data folder. It holds the database and the key nexview made for itself on first start. Add your TMDB key and your Radarr and Sonarr addresses during the setup. More settings are in the Variables tab; add them in the app settings.
