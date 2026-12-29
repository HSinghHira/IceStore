---
site: https://github.com/ProphetSe7en/clonarr
source: https://github.com/ProphetSe7en/clonarr
screenshots: [Add TRaSH profiles, Profile editor, In use custom formats, Quality definitions]
keywords: [TRaSH Guides, Radarr, Sonarr, custom formats, quality profiles, arr, Recyclarr, Notifiarr]
variables:
  - name: URL_BASE
    group: Server
    default: ""
    description: >-
      Path prefix when Clonarr is hosted under a subpath, such as
      /clonarr.
  - name: TRUSTED_NETWORKS
    group: Security
    default: ""
    description: >-
      Addresses or ranges that skip the login
  - name: TRUSTED_PROXIES
    group: Security
    default: ""
    description: >-
      Reverse proxies whose forwarded address is trusted.
---

# Clonarr

Clonarr puts every TRaSH Guides quality profile and custom format in a web page. Pick a profile, change scores if you want, see a dry run, and sync it to Radarr or Sonarr. It keeps them up to date when the guides change, keeps a history you can roll back, and can clone profiles between instances.

## Features

- Every TRaSH Guides quality profile and custom format, ready to sync
- Profile editor with scores, cutoff and a dry run before anything is written
- Auto-sync when the guides change, with history and roll back
- Quality sizes, naming schemes, rename and upgrade search
- Clone profiles between Radarr and Sonarr instances
- Notifications to Discord, Gotify, Pushover, ntfy and Apprise

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8584 in your browser.
2. Make the admin account on the first visit.
3. In Settings, add your Radarr and Sonarr with their addresses and API keys.
4. Open Add Profiles, pick a profile and click Use this profile.

## Before you install

Use your ZimaOS address for Radarr and Sonarr, not localhost. The TRaSH Guides data downloads on the first start, so the first page can take a minute. More settings are in the Variables tab; add them in the app settings.
