---
source: https://github.com/mkbula/qbitwebui
keywords: [qBittorrent, torrent, web UI, VueTorrent, cross-seed, downloads, BitTorrent]
variables:
  - name: DISABLE_REGISTRATION
    group: Sign-in
    default: ""
    description: >-
      Set to true to stop new sign-ups.
  - name: DISABLE_AUTH
    group: Sign-in
    default: ""
    description: >-
      Set to true for single-user mode with no sign-in.
  - name: ALLOW_SELF_SIGNED_CERTS
    group: Network
    default: ""
    description: >-
      Set to true to reach qBittorrent over https with a self-
      signed certificate.
---

# qbitwebui

qbitwebui is a fresh web interface for qBittorrent. Add one or more qBittorrent servers and manage all their torrents from one page, with fast filtering, categories and tags, speed charts, a file browser for your downloads, RSS, search and built-in cross-seeding. Its own accounts keep your qBittorrent passwords encrypted.

## Features

- Many qBittorrent servers in one place
- Fast filters, categories and tags
- Speed charts and stats
- File browser for downloads
- RSS, search and cross-seeding
- Works well on phones

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8722 and register your account.
2. Add your qBittorrent server with its address, user and password.
3. Manage your torrents.

## Before you install

Before you install: qbitwebui needs a qBittorrent server with its Web UI turned on. Register your account first. Set DISABLE_REGISTRATION to true afterwards if others can reach the page. More settings are in the Variables tab; add them in the app settings.
