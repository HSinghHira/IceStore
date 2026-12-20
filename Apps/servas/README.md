---
source: https://github.com/beromir/servas
keywords: [bookmarks, links, bookmark manager]
screenshots: [Home]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APP_URL
    group: Web
    default: "http://localhost"
    description: >-
      The address people use, like http://[ZIMAOS-IP-
      ADDRESS]:7243 or https://bookmarks.example.com.
  - name: SERVAS_SHOW_APP_VERSION
    group: Look
    default: "true"
    description: >-
      Show the Servas version in the app.
  - name: APP_KEY
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that protects sign-ins and data. Blank means one is
      made and kept.
---

# Servas

Servas is a self-hosted bookmark manager. Save links with their titles, sort them with tags and groups, find them again with search, and keep new links in an inbox until you sort them. It has a clean web app, a browser extension, two-factor sign-in, and import and export, and it keeps everything in one SQLite file.

## Features

- Save links with tags
- Groups and smart groups
- Inbox for new links
- Fast search
- Browser extension
- Two-factor sign-in, import and export

## How to use

1. Open the app at /register and make your account.
2. Install the Servas browser extension to save pages in one click.
3. Sort your links with tags and groups.

## Before you install


