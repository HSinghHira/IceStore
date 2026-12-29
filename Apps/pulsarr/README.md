---
site: https://jamcalli.github.io/Pulsarr/
source: https://github.com/jamcalli/Pulsarr
screenshots: [Home, Content router, Approval queue]
keywords: [Plex, watchlist, Sonarr, Radarr, arr, requests, Overseerr, Discord]
variables:
  - name: authenticationMethod
    group: Login
    default: "required"
    description: >-
      required, requiredExceptLocal (no sign-in from your home
      network) or disabled.
  - name: cookieSecured
    group: Login
    default: "false"
    description: >-
      Set to true when Pulsarr is behind HTTPS.
  - name: baseUrl
    group: Webhooks
    default: "http://localhost"
    description: >-
      Address Sonarr and Radarr use to reach Pulsarr. Easier to
      set in the app with Fix the address.
  - name: port
    group: Webhooks
    default: "3003"
    description: >-
      Port Sonarr and Radarr use to reach Pulsarr. Set it to 8587.
  - name: basePath
    group: Server
    default: "/"
    description: >-
      Path prefix behind a reverse proxy.
  - name: logLevel
    group: Server
    default: "info"
    description: >-
      fatal, error, warn, info, debug, trace or silent.
  - name: allowIframes
    group: Server
    default: "false"
    description: >-
      Set to true to show Pulsarr inside another dashboard.
  - name: dbType
    group: Database
    default: "sqlite"
    description: >-
      sqlite or postgres.
  - name: dbConnectionString
    group: Database
    default: ""
    description: >-
      Full PostgreSQL connection string when dbType is postgres.
---

# Pulsarr

Pulsarr watches the Plex watchlists of your account and your Plex friends. New titles go to the right Sonarr or Radarr instance through rules you build, and the person who added them gets a message when they are ready. Your friends do it all from the Plex app, with no extra account.

## Features

- Watchlist sync for you and your Plex friends, within seconds with Plex Pass
- Content router with rules on genre, user, year, language, ratings and more
- Several Sonarr and Radarr instances
- Approvals and quotas per user, from the web page or Discord
- Notifications by Discord, Apprise, Plex and more when titles are ready
- Delete sync and session monitoring

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8587 in your browser and create the admin account.
2. Link your Plex account in the setup dialog.
3. Add Sonarr and Radarr with their addresses and API keys.
4. When asked to fix the webhook address, pick IP address and use your ZimaOS address with port 8587.

## Before you install

Each friend's Plex watchlist must be visible to friends in their Plex privacy settings, or it looks empty. Use your ZimaOS address for Sonarr and Radarr, not localhost. More settings are in the Variables tab; add them in the app settings.
