---
source: https://github.com/ZacharyArthur/tasterr
keywords: [recommendations, movies, tv shows, plex, jellyfin, discovery, Netflix]
screenshots: [Home, Title details, Search, Watching together]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: Health, path: /api/v1/health, icon: server }
variables:
  - name: TASTERR_SECRET_KEY
    group: Security
    default: ""
    description: >-
      Encrypts linked Plex tokens, Seerr cookies and Trakt tokens.
      Made on first start and kept in /data/secrets.env; never change
      it afterwards, or members have to link their accounts again.
  - name: SEERR_EXTERNAL_URL
    group: Seerr
    default: ""
    description: >-
      The Seerr address people's browsers use, for "Request in Seerr"
      links, like http://[ZIMAOS-IP-ADDRESS]:5055.
  - name: PLEX_SERVER_ID
    group: Plex
    default: ""
    description: >-
      Your Plex server's machine identifier (Plex Web, Settings,
      General). Turns on Plex sign-in without Seerr; only members of
      that server get in.
  - name: TASTERR_PLEX_MAX_CONNECTION_PROBES
    group: Plex
    default: "6"
    description: >-
      How many addresses of each Plex server to try (3-12).
  - name: JELLYFIN_INTERNAL_URL
    group: Jellyfin
    default: ""
    description: >-
      Your Jellyfin address as this server reaches it, like
      http://[ZIMAOS-IP-ADDRESS]:8096. Needs JELLYFIN_API_KEY too.
  - name: JELLYFIN_API_KEY
    group: Jellyfin
    default: ""
    description: >-
      An API key from Jellyfin Dashboard, Advanced, API Keys.
  - name: JELLYFIN_ALLOW_EMPTY_PASSWORD
    group: Jellyfin
    default: "false"
    description: >-
      true lets Jellyfin accounts without a password sign in.
  - name: TRAKT_CLIENT_ID
    group: Trakt
    default: ""
    description: >-
      Client ID of your own Trakt app (redirect URI http://localhost),
      to import watch history. Never used for sign-in.
  - name: TRAKT_CLIENT_SECRET
    group: Trakt
    default: ""
    description: >-
      Client secret of that Trakt app, if it has one.
  - name: TASTERR_SIGN_IN_METHODS
    group: Household
    default: ""
    description: >-
      Lock which sign-ins are shown, as a JSON list like
      ["jellyfin"] or ["plex","seerr"]. Empty lets admins choose in
      Settings.
  - name: TASTERR_WATCH_HISTORY_DAYS
    group: Household
    default: "365"
    description: >-
      How many days of Plex or Jellyfin history the first sync reads
      (1-3650).
  - name: TASTERR_HIDE_LIBRARY_ITEMS
    group: Household
    default: ""
    description: >-
      true or false locks hiding titles you already have. Empty
      leaves it to the admin setting.
  - name: TASTERR_HIDE_WATCHED_ITEMS
    group: Household
    default: ""
    description: >-
      true or false locks hiding watched titles (on by default).
      Empty leaves it to the admin setting.
  - name: TASTERR_EXCLUDED_SERVICE_IDS
    group: Household
    default: ""
    description: >-
      A JSON list of up to eight TMDB streaming provider IDs to leave
      out, like [8]. [] clears and locks it.
  - name: TASTERR_FORWARDED_ALLOW_IPS
    group: Network
    default: "127.0.0.1"
    description: >-
      IP addresses or CIDRs of your reverse proxy, so Tasterr trusts
      its forwarded headers. Never *.
---

# Tasterr

Tasterr is a Netflix-style discovery page for your home media setup. It shows the TMDB catalog with what you already have in Plex or Jellyfin, lets everyone request titles through Seerr, and learns a separate taste profile for each person from what they watch.

## Features

- Discovery rails, search and title details from TMDB
- Sign in with Plex, Jellyfin or Seerr
- A taste profile for each household member, learned from Plex, Jellyfin, Seerr and optional Trakt history
- Availability badges and requests through Seerr
- Continue Watching from Plex and Jellyfin
- Something for Everyone Tonight, a mix for people watching together

## How to use

1. Add your TMDB API key and at least one sign-in (Seerr, Plex or Jellyfin) in the app settings.
2. Open Tasterr and sign in with that account.
3. Like, dismiss and request titles; the picks get better as Tasterr learns.

## Before you install

Tasterr needs two things before it is useful:

- **A TMDB API key** (free, v3) from https://www.themoviedb.org/settings/api, in TMDB_API_KEY.
- **At least one sign-in.** Tasterr has no accounts of its own. Set SEERR_INTERNAL_URL (like http://[ZIMAOS-IP-ADDRESS]:5055) and SEERR_API_KEY for Seerr or Overseerr, or PLEX_SERVER_ID for Plex, or JELLYFIN_INTERNAL_URL and JELLYFIN_API_KEY for Jellyfin (Variables tab). Use your ZimaOS IP, not localhost: localhost is the Tasterr container itself.

If Tasterr says **"Sign-in is currently unavailable"**, none of these is complete yet: a Seerr address without its API key, or a Jellyfin address without its key, counts as not set. The app's log has a line starting with `sign-in:` that says which ones are on and what is missing; fix it in the app settings and restart.

Admins in Seerr, Jellyfin or the owner of the pinned Plex server are admins in Tasterr. TASTERR_SECRET_KEY is made on the first start and kept in `secrets.env` in the data folder; back that folder up. Tasterr is at http://[ZIMAOS-IP-ADDRESS]:7112.
