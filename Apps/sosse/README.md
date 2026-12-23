---
site: https://sosse.io
source: https://github.com/biolds/sosse
screenshots: [Administration, Search page]
keywords: [search engine, crawler, web archive, offline, bookmarks, change detection, selenium]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SOSSE_ADMIN_USER
    group: First start
    default: "admin"
    description: >-
      The user name of the first admin. Only used on the very first start.
  - name: SOSSE_ADMIN_PASSWORD
    group: First start
    default: ""
    description: >-
      The first admin password. Empty: one is made and shown in the log.
---

# SOSSE

SOSSE (Selenium Open Source Search Engine) crawls the sites you choose and makes them searchable. It can render pages in a real browser, keep offline copies and screenshots, watch pages for changes and turn them into feeds.

## Features

- Crawl and search the sites you pick
- Pages rendered in a real Chromium browser
- Offline copies and screenshots of pages
- Watch pages for changes, with Atom feeds
- Shortcuts to other search engines
- Users, collections, tags and a REST API

## How to use

1. Open the SOSSE log in the ZimaOS app settings and copy the admin password.
2. Open SOSSE and sign in as admin.
3. Under Administration, click Crawl a new URL and add a site.

## Before you install

SOSSE runs its own PostgreSQL, nginx and Chromium in one container (amd64 only). Upstream makes the first admin as admin / admin; this build makes a password for each install and shows it in the log.
