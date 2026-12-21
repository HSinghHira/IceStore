---
source: https://github.com/SamTV12345/PodFetch
keywords: [podcasts, podcast manager, podcast player, downloads]
screenshots: [Podcasts, Episode search, Info page]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: BASIC_AUTH
    group: Sign-in
    default: ""
    description: >-
      true turns on a login. Needs USERNAME and PASSWORD too.
  - name: USERNAME
    group: Sign-in
    default: ""
    description: >-
      The login user name.
  - name: PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The login password.
  - name: OIDC_AUTH
    group: Sign-in
    default: ""
    description: >-
      true turns on sign-in with OpenID Connect (not together with
      BASIC_AUTH).
  - name: OIDC_AUTHORITY
    group: Sign-in
    default: ""
    description: >-
      Your provider's issuer address, like https://id.example.com.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID (a public client with PKCE).
  - name: OIDC_REDIRECT_URI
    group: Sign-in
    default: ""
    description: >-
      PodFetch's address followed by /ui/.
  - name: OIDC_SCOPE
    group: Sign-in
    default: "openid profile email"
    description: >-
      The scopes to ask for.
  - name: OIDC_JWKS
    group: Sign-in
    default: ""
    description: >-
      Your provider's JWKS address.
  - name: SUB_DIRECTORY
    group: Network
    default: ""
    description: >-
      Serve PodFetch under a sub-path behind a reverse proxy, like
      /podfetch.
---

# PodFetch

PodFetch subscribes to podcasts, downloads new episodes to your server and plays them in a web player. Search the iTunes and Podcast Index directories, and sync your listening with gPodder-compatible phone apps.

## Features

- Search and subscribe to podcasts, or add any RSS feed
- New episodes downloaded on a schedule
- Web player that remembers where you stopped
- Sync with gPodder-compatible apps like AntennaPod
- Your own RSS feeds of downloaded episodes
- Users with roles, basic auth or OpenID Connect

## How to use

1. Open PodFetch from the ZimaOS dashboard.
2. Search for a podcast and subscribe.
3. Play an episode, or wait for new ones to download.

## Before you install

- **Episodes go to `/DATA/Media/Podcasts`** on ZimaOS, so other apps can play them too.
- **There is no login by default.** Add `BASIC_AUTH=true` with `USERNAME` and `PASSWORD` in the app settings (all three, or it will not start), or use OpenID Connect.
- New episodes are checked every 60 minutes; change `POLLING_INTERVAL`.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

PodFetch is at http://[ZIMAOS-IP-ADDRESS]:7138.
