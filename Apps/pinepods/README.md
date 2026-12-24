---
site: https://www.pinepods.online/
source: https://github.com/madeofpendletonwool/PinePods
screenshots: [Home dashboard, Podcast library, Episode page]
keywords: [podcast, podcasts, rss, gpodder, antennapod, audio, player, self-hosted podcast server, Audiobookshelf]
services:
  - { name: Web app, path: /, icon: monitor }
variables:
  - name: SEARCH_ENABLED
    group: Server
    default: "true"
    description: >-
      Lets you search for new podcasts through the free PinePods search service. Set false to turn podcast search off.
  - name: PEOPLE_ENABLED
    group: Server
    default: "true"
    description: >-
      Shows hosts and guests from the PinePods people service. Set false to turn it off.
  - name: DEFAULT_LANGUAGE
    group: Server
    default: "en"
    description: >-
      The language for new users, like en, de, fr or es. Each user can change it later.
  - name: HOSTNAME
    group: Server
    default: ""
    description: >-
      The address you open PinePods at, like http://192.168.1.20:7613. Used in the RSS feed links PinePods makes. Without it, links use the address each request came in on.
  - name: DEBUG_MODE
    group: Server
    default: "false"
    description: >-
      Set to true for more detailed logs while you troubleshoot.
  - name: SEARCH_API_URL
    group: Server
    default: "https://search.pinepods.online/api/search"
    description: >-
      The podcast search service. Change it only if you run your own PinePods search API.
  - name: PEOPLE_API_URL
    group: Server
    default: "https://people.pinepods.online"
    description: >-
      The hosts and guests service. Change it only if you run your own.
  - name: OIDC_PROVIDER_NAME
    group: Single sign-on
    default: ""
    description: >-
      Name of an OpenID Connect provider (Authentik, Keycloak, Pocket ID) to sign in with. Set it with the OIDC_CLIENT_ID, OIDC_CLIENT_SECRET and the provider URLs below.
  - name: OIDC_CLIENT_ID
    group: Single sign-on
    default: ""
    description: >-
      The client ID from your OpenID Connect provider.
  - name: OIDC_CLIENT_SECRET
    group: Single sign-on
    default: ""
    description: >-
      The client secret from your OpenID Connect provider.
  - name: OIDC_AUTHORIZATION_URL
    group: Single sign-on
    default: ""
    description: >-
      The provider's authorization URL.
  - name: OIDC_TOKEN_URL
    group: Single sign-on
    default: ""
    description: >-
      The provider's token URL.
  - name: OIDC_USER_INFO_URL
    group: Single sign-on
    default: ""
    description: >-
      The provider's user info URL.
  - name: OIDC_BUTTON_TEXT
    group: Single sign-on
    default: ""
    description: >-
      The text on the sign-in button, like Sign in with Authentik.
  - name: OIDC_DISABLE_STANDARD_LOGIN
    group: Single sign-on
    default: "false"
    description: >-
      Set to true to hide the user name and password form and allow only single sign-on.
---

# PinePods

PinePods is a podcast app that runs on your own server. It keeps your subscriptions, queue and listening progress in one place for every person in the house, plays in the browser and syncs with the PinePods phone and desktop apps and with gpodder apps like AntennaPod.

## Features

- Search and subscribe to podcasts, or add any RSS feed
- Download episodes to your server for offline listening
- Queue, saved episodes, smart playlists and listening history
- Chapters, transcripts and video podcasts
- Several users, each with their own library and settings
- Built-in gpodder sync for AntennaPod and other podcast apps
- Runs as one container with SQLite, no database server needed

## How to use

1. Open PinePods from your dashboard.
2. Create the admin account on the first page.
3. Search for a podcast and subscribe.

## Before you install

No settings are needed. With no database server set, PinePods keeps its database in one SQLite file in the app's data folder, with its caches in memory, so there is no database server to run.

Create the admin account right after installing: whoever opens the page first can do it. Your own audio files go in `/DATA/Media/Podcasts` for the Add Local Podcast feature. Podcast search and the hosts and guests list use the free PinePods services online; set `SEARCH_ENABLED` or `PEOPLE_ENABLED` to `false` to turn them off.
