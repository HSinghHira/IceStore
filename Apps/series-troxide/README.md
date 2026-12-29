---
site: https://github.com/MaarifaMaarifa/series-troxide
source: https://github.com/linuxserver/docker-series-troxide
screenshots: [Discover, Watchlist, Statistics, Series]
keywords: [series troxide, tv tracker, series tracker, tv shows, episodes, trakt]
variables:
  - name: CUSTOM_USER
    group: Login
    default: "zima"
    description: >-
      The username for the web desktop.
  - name: PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
---

# Series Troxide

Series Troxide is a simple TV series tracker. Find shows, see what airs next, mark episodes as watched and get statistics on what you have seen, with data from TVmaze. This app runs it on your home server, shown in a browser tab.

## Features

- Discover and search TV shows
- Upcoming episodes
- Mark episodes as watched
- Watch statistics
- Import and export your list
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8175 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Search for a show and add it to your list.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8175` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
