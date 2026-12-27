---
site: https://nzbget.com
source: https://github.com/nzbgetcom/nzbget
keywords: [usenet, nzb, downloader, newsgroups, sonarr, radarr, arr, sabnzbd]
variables:
  - name: NZBGET_USER
    group: Login
    default: "nzbget"
    description: >-
      The username.
  - name: NZBGET_PASS
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start, shown
      in the CREDENTIALS box.
---

# NZBGet

NZBGet downloads from Usenet with very little memory and CPU, so it runs well even on small home servers. It checks, repairs and unpacks downloads on its own, works with Sonarr, Radarr and Lidarr, and has a web interface with a queue, history, speed limits and a scheduler.

## Features

- Fast downloads with little CPU and memory
- Checks, repairs and unpacks on its own
- Categories, priorities, schedules and speed limits
- Works with Sonarr, Radarr and Lidarr through its API
- Extension scripts for post-processing

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open NZBGet from the your dashboard and sign in.
3. In Settings, News-Servers, add your Usenet provider.
4. Add NZBGet to Sonarr and Radarr with its address and login.

## Before you install

NZBGet makes its login on first start: open the app's logs and find the box marked CREDENTIALS. Add your Usenet provider in Settings, News-Servers.
