---
source: https://github.com/miniflux/v2
keywords: [rss, feed reader, news, rss reader, Feedly]
screenshots: [Unread articles, Reading an article]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: API, path: /v1/, icon: code }
variables:
  - name: BASE_URL
    group: Address
    default: "http://localhost/"
    description: >-
      The address you open Miniflux at, like http://192.168.1.20:7038 or
      https://news.example.com. Needed for sign-in with OpenID Connect and
      for links in the API; the web app works without it.
  - name: POLLING_FREQUENCY
    group: Feeds
    default: "60"
    description: >-
      How often feeds are checked, in minutes.
  - name: BATCH_SIZE
    group: Feeds
    default: "100"
    description: >-
      How many feeds are checked in each round.
  - name: POLLING_SCHEDULER
    group: Feeds
    default: "round_robin"
    description: >-
      round_robin checks every feed equally; entry_frequency checks busy
      feeds more often.
  - name: WORKER_POOL_SIZE
    group: Feeds
    default: "16"
    description: >-
      How many feeds are downloaded at the same time.
  - name: FETCHER_ALLOW_PRIVATE_NETWORKS
    group: Feeds
    default: "0"
    description: >-
      Set 1 to follow feeds on your home network (192.168.x.x and the like).
      They are blocked by default.
  - name: HTTP_CLIENT_TIMEOUT
    group: Feeds
    default: "20"
    description: >-
      Seconds to wait for a feed before giving up.
  - name: HTTP_CLIENT_PROXY
    group: Feeds
    default: ""
    description: >-
      A proxy for fetching feeds, like http://192.168.1.20:8118.
  - name: HTTP_CLIENT_USER_AGENT
    group: Feeds
    default: ""
    description: >-
      The browser name Miniflux sends to websites. Empty means Miniflux's own.
  - name: YOUTUBE_API_KEY
    group: Feeds
    default: ""
    description: >-
      A YouTube Data API key, used to show video lengths.
  - name: FETCH_YOUTUBE_WATCH_TIME
    group: Feeds
    default: "0"
    description: >-
      Set 1 to show how long YouTube videos are.
  - name: CLEANUP_ARCHIVE_READ_DAYS
    group: Cleanup
    default: "60"
    description: >-
      Days to keep read articles. Starred articles are always kept.
  - name: CLEANUP_ARCHIVE_UNREAD_DAYS
    group: Cleanup
    default: "180"
    description: >-
      Days to keep unread articles.
  - name: CLEANUP_FREQUENCY_HOURS
    group: Cleanup
    default: "24"
    description: >-
      How often old articles are cleaned up, in hours.
  - name: MEDIA_PROXY_MODE
    group: Privacy
    default: "http-only"
    description: >-
      Load images through Miniflux: none, http-only (only images from plain
      http sites) or all.
  - name: OAUTH2_PROVIDER
    group: Sign-in
    default: ""
    description: >-
      oidc or google to sign in with another account. Needs BASE_URL.
  - name: OAUTH2_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID from your sign-in provider.
  - name: OAUTH2_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret from your sign-in provider.
  - name: OAUTH2_REDIRECT_URL
    group: Sign-in
    default: ""
    description: >-
      BASE_URL followed by /oauth2/oidc/callback (or /oauth2/google/callback).
  - name: OAUTH2_OIDC_DISCOVERY_ENDPOINT
    group: Sign-in
    default: ""
    description: >-
      Your OpenID Connect server, like https://auth.example.com.
  - name: OAUTH2_OIDC_PROVIDER_NAME
    group: Sign-in
    default: "OpenID Connect"
    description: >-
      The name on the sign-in button.
  - name: OAUTH2_USER_CREATION
    group: Sign-in
    default: "0"
    description: >-
      Set 1 to make a Miniflux user for anyone who signs in with the provider.
  - name: DISABLE_LOCAL_AUTH
    group: Sign-in
    default: "0"
    description: >-
      Set 1 to turn off the user name and password form (only the provider
      or proxy can sign people in).
  - name: AUTH_PROXY_HEADER
    group: Sign-in
    default: ""
    description: >-
      Trust a user name sent by your reverse proxy in this header.
  - name: AUTH_PROXY_USER_CREATION
    group: Sign-in
    default: "0"
    description: >-
      Set 1 to make users the proxy names that don't exist yet.
  - name: TRUSTED_REVERSE_PROXY_NETWORKS
    group: Sign-in
    default: ""
    description: >-
      The networks your reverse proxy is in, like 172.17.0.0/16. Needed
      for proxy sign-in.
  - name: WEBAUTHN
    group: Sign-in
    default: "0"
    description: >-
      Set 1 for passkeys. Only works over https with BASE_URL set.
  - name: METRICS_COLLECTOR
    group: Advanced
    default: "0"
    description: >-
      Set 1 for Prometheus metrics at /metrics.
  - name: METRICS_ALLOWED_NETWORKS
    group: Advanced
    default: "127.0.0.1/8"
    description: >-
      Who may read /metrics, like 192.168.1.0/24.
  - name: LOG_LEVEL
    group: Advanced
    default: "info"
    description: >-
      debug, info, warning or error.
  - name: MAINTENANCE_MODE
    group: Advanced
    default: "0"
    description: >-
      Set 1 to show a maintenance page instead of the app.
---

# Miniflux

Miniflux is a minimalist RSS and Atom feed reader. It is fast, has no clutter and works well on phones. PostgreSQL is built in, so it is one container with nothing else to set up.

## Features

- RSS, Atom, JSON Feed and OPML import and export
- Clean reading view that strips ads and trackers
- Keyboard shortcuts, search, starred and read-later lists
- Fever and Google Reader APIs for mobile apps
- Send articles to Pocket, Wallabag, Readeck, Linkding and more
- Several users, with OpenID Connect or reverse proxy sign-in

## How to use

1. Start the installation.
2. Open the app's logs and find the box marked CREDENTIALS.
3. Open Miniflux at http://[ZIMAOS-IP-ADDRESS]:7038 and sign in with that user name and password.
4. Add a feed with its website address, or import an OPML file.

## Before you install

Every install makes its own admin password on first start, unless you set ADMIN_PASSWORD. It is in the app's logs (the box marked CREDENTIALS) and in `/DATA/AppData/miniflux/data/.admin_password`. Miniflux only makes the admin on the first start; change the password later in Settings.

Feeds on your home network (RSS-Bridge or another app on ZimaOS) are blocked by default. Add `FETCHER_ALLOW_PRIVATE_NETWORKS=1` in the app settings to follow them.

Mobile apps connect with the Fever or Google Reader API: turn them on in Miniflux under Settings, Integrations.
