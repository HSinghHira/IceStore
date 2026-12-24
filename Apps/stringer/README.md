---
source: https://github.com/stringer-rss/stringer
screenshots: [Stories, Feeds, Keyboard shortcuts]
keywords: [rss, feed reader, news, atom, opml, Google Reader, Feedly]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ENFORCE_SSL
    group: Server
    default: "false"
    description: >-
      Set to true when Stringer sits behind a reverse proxy with HTTPS, so it only answers on https.
---

# Stringer

Stringer is an anti-social RSS reader. No sharing buttons, no algorithms, just your feeds, fetched every few minutes and shown in a clean list you can read with the keyboard. PostgreSQL runs inside the app.

## Features

- Clean reading list of new stories from all your feeds
- Keyboard shortcuts for everything
- Import and export your feeds as OPML
- Star stories to keep them
- Works with the Fever API for mobile reader apps

## How to use

1. Open Stringer from your dashboard.
2. Set your password on the first page.
3. Add feeds or import an OPML file, then read.

## Before you install

Nothing needs to be set. On the first visit you set the password and add your feeds. New stories are fetched every five minutes. PostgreSQL and Stringer's secret keys are kept in the app's data folder.
