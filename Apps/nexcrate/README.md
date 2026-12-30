---
site: https://github.com/DerKezorm/nexcrate
source: https://github.com/DerKezorm/nexcrate
screenshots: [Library, Movie, Releases]
keywords: [Radarr, Sonarr, Lidarr, movies, TV shows, music, arr, media manager]
variables:
  - name: NEXCRATE_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexcrate, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXCRATE_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXCRATE_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXCRATE_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexcrate

nexcrate manages movies, shows and music in one app, in place of Radarr, Sonarr and Lidarr. A movie or a show can have several versions, such as Full HD and 4K, each with its own profile and folder. It searches your Newznab and Torznab indexers and sends downloads to the usual Usenet and torrent clients.

## Features

- Movies, shows and music in one app
- Several versions of one title, like Full HD and 4K
- Profiles with the TRaSH Guides rules built in
- Search over Newznab and Torznab indexers
- Downloads through the usual Usenet and torrent clients
- Switch over from an existing Radarr, Sonarr and Lidarr

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8640 in your browser.
2. Follow the setup and make your account. The first account runs the server.

## Before you install

Make your account right after the install. Until then anyone on your network who opens the page could make it. Back up the data folder. It holds the database and the key nexcrate made for itself on first start. Add your indexers and your download client in the settings, then pick your media folders in /media. More settings are in the Variables tab; add them in the app settings.
