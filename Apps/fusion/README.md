---
source: https://github.com/0x2E/fusion
screenshots: [Articles, Reading]
keywords: [rss, feed reader, news, atom, fever api, google reader, Feedly, Miniflux]
variables:
  - name: FUSION_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Your own sign-in password. Leave it out to use the one made on first
      start, shown in the CREDENTIALS box.
  - name: FUSION_ALLOW_PRIVATE_FEEDS
    group: Features
    default: "false"
    description: >-
      Set to true to subscribe to feeds on your home network or localhost.
  - name: FUSION_OIDC_ISSUER
    group: Sign in with OIDC
    default: ""
    description: >-
      Your OIDC provider's address, like
      https://auth.example.com/realms/main. Turns on single sign-on.
  - name: FUSION_OIDC_CLIENT_ID
    group: Sign in with OIDC
    default: ""
    description: >-
      The client ID from your OIDC provider.
  - name: FUSION_OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      The client secret from your OIDC provider.
  - name: FUSION_OIDC_ALLOWED_USER
    group: Sign in with OIDC
    default: ""
    description: >-
      The one email or subject that may sign in. Strongly recommended with
      OIDC.
  - name: FUSION_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Reverse proxy addresses (IPs or CIDRs), comma separated, whose
      X-Forwarded-For Fusion trusts.
---

# Fusion

Fusion is a lightweight RSS and Atom reader for one person. Subscribe to your feeds, read in a clean, quiet layout on desktop or phone, and keep your favourite feed apps in sync through the Fever and Google Reader APIs.

## Features

- Clean reader with side or centered layout, light and dark themes
- Full-text search, regex filter rules and bookmarks
- OPML import and export, and keyboard shortcuts
- Fever and Google Reader APIs for mobile feed apps
- Installs as an app on your phone (PWA)
- Optional sign-in with OIDC single sign-on

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open Fusion from the your dashboard and sign in with that password.
3. Add a feed address, or import your OPML file, and start reading.

## Before you install

Fusion is for one person and needs a password. Every install makes its own on first start, shown in the app's logs in the box marked CREDENTIALS and saved in `/DATA/AppData/fusion/data/.icestore-password`; to choose your own, set `FUSION_PASSWORD` in the app settings. Feeds on your home network are blocked unless you set `FUSION_ALLOW_PRIVATE_FEEDS` to true. Every optional setting is in the Variables tab. The app starts in a few seconds.
