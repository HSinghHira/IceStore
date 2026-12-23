---
site: https://github.com/zniehna/pier-dashboard
source: https://github.com/zniehna/pier-dashboard
screenshots: [Home, Light theme, News]
keywords: [dashboard, start page, homepage, bookmarks, links, homelab, Homer]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SETUP_CODE
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first sign-in, at least 8 characters.
      Empty: a random code is written to the log.
  - name: TRUSTED_PROXIES
    group: Security
    default: ""
    description: >-
      Comma-separated proxy addresses allowed to send X-Forwarded-Proto.
      Default: any private network.
  - name: PUBLIC_IP_URL
    group: Network
    default: "api.ipify.org"
    description: >-
      The service that tells Pier your public IP. off turns it off.
---

# Pier

Pier is a start page for your home lab. It shows your apps as tiles with a live status dot, groups bookmarks into categories, and can add pages for news and podcasts. Everything is edited in place, with no config files.

## Features

- App tiles with an online check
- Bookmark categories you drag into order
- News and podcast pages from feeds
- Light and dark themes
- Several users, with admins and normal users
- Edit in place, no YAML

## How to use

1. Open Pier from the your dashboard.
2. Type the setup code from the Pier log and make the first account.
3. Add your apps and bookmarks right on the page.

## Before you install

Nothing needs to be set. The first visit asks for a setup code: it is in the Pier log (ZimaOS app settings), or set your own in `SETUP_CODE` (Variables tab) before you install. The first account becomes the admin.
