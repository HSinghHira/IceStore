---
site: https://joinmastodon.org/
source: https://github.com/linuxserver/docker-mastodon
keywords: [mastodon, fediverse, social network, activitypub, twitter, microblogging, decentralized]
variables:
  - name: WEB_DOMAIN
    group: Server
    default: ""
    description: >-
      A different domain for the web pages, if usernames use LOCAL_DOMAIN
      but the site lives elsewhere. Set it before the first start.
  - name: SINGLE_USER_MODE
    group: Server
    default: "false"
    description: >-
      true for a one-person server: the home page shows your profile.
  - name: ADMIN_USERNAME
    group: Owner
    default: "admin"
    description: >-
      The username of the owner account made on first start.
  - name: ADMIN_EMAIL
    group: Owner
    default: ""
    description: >-
      The owner email. Blank uses admin@LOCAL_DOMAIN.
  - name: SMTP_SERVER
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: SMTP_LOGIN
    group: Email
    default: ""
    description: >-
      The mail username.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      The mail password.
  - name: SMTP_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      The address emails come from, like notifications@example.com.
  - name: DEFAULT_LOCALE
    group: Server
    default: ""
    description: >-
      The default language, like en or de.
  - name: ES_ENABLED
    group: Search
    default: "false"
    description: >-
      true to use Elasticsearch for full-text search (needs ES_HOST).
  - name: ES_HOST
    group: Search
    default: ""
    description: >-
      The Elasticsearch server.
  - name: S3_ENABLED
    group: Media
    default: "false"
    description: >-
      true to keep media in S3-compatible storage.
  - name: TRUSTED_PROXY_IP
    group: Network
    default: ""
    description: >-
      Addresses of reverse proxies to trust, comma separated.
  - name: SECRET_KEY_BASE
    group: Secrets
    default: ""
    description: >-
      Leave blank: made on first start.
---

# Mastodon

Mastodon is free, open-source social networking that is not owned by one company. Servers talk to each other, so people on your server can follow and talk with anyone on Mastodon and the wider fediverse. This app runs a whole Mastodon server, with its PostgreSQL database and Redis inside, so it is one app with one folder.

## Features

- Your own server in the fediverse, on your own domain
- Posts, follows, lists, hashtags and polls
- Works with the Mastodon apps on phones
- Moderation tools and invites
- PostgreSQL and Redis built in, every secret made for you

## How to use

1. Pick a domain for your server and point a reverse proxy or tunnel (like Cloudflare Tunnel or Nginx Proxy Manager) with https for it at port 8542 on your ZimaOS.
2. Set LOCAL_DOMAIN to that domain and install.
3. Wait for the first start (it can take 10 minutes), then open the app's logs and find the box marked CREDENTIALS with the owner login.
4. Open https://your-domain and sign in.

## Before you install

Mastodon needs your own domain with https. Set LOCAL_DOMAIN to it before the first start, because it cannot change later. Point a reverse proxy or tunnel for that domain at port 8542 on this server. The owner login is in the app's logs, in the box marked CREDENTIALS, after the first start. For email (sign-ups, password resets) add the SMTP settings in the app settings.
