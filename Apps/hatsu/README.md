---
site: https://hatsu.cli.rs/
source: https://github.com/importantimport/hatsu
keywords: [activitypub, fediverse, mastodon, static site, blog, rss, bridge, Bridgy Fed]
variables:
  - name: HATSU_NODE_NAME
    group: Server
    default: ""
    description: >-
      Name shown for this server in NodeInfo.
  - name: HATSU_NODE_DESCRIPTION
    group: Server
    default: ""
    description: >-
      Description shown in NodeInfo.
  - name: HATSU_ACCESS_TOKEN
    group: Security
    default: ""
    description: >-
      Your own Admin API token. Blank uses the one made on the first start.
  - name: HATSU_DATABASE_URL
    group: Server
    default: ""
    description: >-
      A sqlite: or postgres: URL. Blank uses the SQLite file in the data folder.
  - name: HATSU_LOG
    group: Server
    default: "info"
    description: >-
      Log level, in RUST_LOG format.
---

# Hatsu

Hatsu is a self-hosted bridge between a static website and the fediverse. It reads your site's feed and publishes every new post as an ActivityPub account, so people on Mastodon, Misskey and other servers can follow your blog, and their replies and likes come back to your site. Nothing on the site itself needs to change beyond a few redirects.

## Features

- Turns a site feed (RSS, Atom or JSON Feed) into an ActivityPub account
- Fediverse followers get every new post
- Replies, likes and boosts collected for your site
- Works with any static site generator
- Small Rust server with a SQLite database
- Admin API to add more sites

## How to use

1. Point a domain with https (reverse proxy or tunnel) at port 8390.
2. Set HATSU_DOMAIN to that domain and HATSU_PRIMARY_ACCOUNT to your site's domain.
3. Add the .well-known redirects from the Hatsu docs to your site.
4. Search for @your-site-domain@your-site-domain on Mastodon and follow it.

## Before you install

Before you install, set HATSU_DOMAIN to the domain that points at this app with https, and HATSU_PRIMARY_ACCOUNT to your blog's domain. The app waits until both are set. The fediverse only talks to https addresses, so a reverse proxy or tunnel with your domain is needed. The Admin API token is in the CREDENTIALS box of the app's log.
