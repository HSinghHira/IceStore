---
site: https://github.com/windoze95/cantinarr
source: https://github.com/windoze95/cantinarr
screenshots: [Discover, Seasons]
keywords: [requests, overseerr, jellyseerr, radarr, sonarr, media server, plex, jellyfin]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CANTINARR_PUSH_GATEWAY_URL
    group: Push
    default: ""
    description: >-
      The push gateway, like https://push.cantinarr.com. Empty: push is
      off.
  - name: CANTINARR_PUSH_API_KEY
    group: Push
    default: ""
    description: >-
      A fixed push key. Empty: Cantinarr signs up on its own.
  - name: CANTINARR_PUSH_ENROLL_TOKEN
    group: Push
    default: ""
    description: >-
      Only for a gateway that needs an enroll token.
  - name: CANTINARR_MEDIA_ROOTS
    group: Downloads
    default: ""
    description: >-
      Container folders people may download from, comma separated, like
      /media. Add a matching folder in the app settings.
---

# Cantinarr

Cantinarr puts requests for movies and shows and control of your media server in one app for the household. Family members ask for something to watch, you approve it, and Cantinarr sends it to Radarr or Sonarr and tells them when it is ready.

## Features

- Requests for movies and shows, with approvals
- Connects to Radarr, Sonarr and your media server
- Push notifications when a request is ready
- Users and roles for the household
- Phone apps that pair with your server
- Optional downloads of finished media

## How to use

1. Open Cantinarr from the your dashboard.
2. Go through the setup to make the admin account.
3. Add Radarr, Sonarr and your media server.

## Before you install

Nothing needs to be set. Make the admin account in the setup right after the install. Push notifications to the phone apps need `CANTINARR_PUSH_GATEWAY_URL` (Variables tab), for example the community relay https://push.cantinarr.com.
