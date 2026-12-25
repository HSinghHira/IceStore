---
site: https://about.readflow.app/
source: https://github.com/ncarlier/readflow
screenshots: [Inbox]
keywords: [read later, articles, newsletters, rss, webhooks, offline reading, Pocket, Wallabag]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: READFLOW_AUTHN_ADMINS
    group: Access
    default: "admin"
    description: >-
      User names that are admins
  - name: READFLOW_LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much the log shows: debug, info, warn or error.
  - name: READFLOW_AVATAR_SERVICE_PROVIDER
    group: Server
    default: "https://robohash.org/{seed}?set=set4&size=48x48"
    description: >-
      Where user pictures come from.
  - name: READFLOW_SRAPING_BLOCK_LIST
    group: Server
    default: ""
    description: >-
      A list of ad and tracker hosts to block when reading pages (a file or https link).
  - name: READFLOW_PDF_SERVICE_PROVIDER
    group: Server
    default: ""
    description: >-
      A Gotenberg address for PDF downloads, like http://[ZIMAOS-IP-ADDRESS]:3000/forms/chromium/convert/html.
  - name: READFLOW_IMAGE_PROXY_URL
    group: Server
    default: ""
    description: >-
      An imagor address to resize article pictures.
---

# readflow

readflow is a place to read articles. Send it links from the browser or your phone, newsletters by email, RSS feeds through Feedpushr or articles from other apps through webhooks, and read them later without ads or trackers. Sort them into categories, save them as HTML, PDF, EPUB or ZIP, and send them on to Pocket, Wallabag, Shaarli and others. It works as a phone app too. PostgreSQL runs inside this one app.

## Features

- One inbox for articles from links, feeds, newsletters and webhooks
- Categories, with rules to sort new articles
- Offline reading and downloads as HTML, PDF, EPUB or ZIP
- Outgoing webhooks to Pocket, Wallabag, Shaarli, S3 and more
- Notifications for new articles
- Works as a phone app (PWA)

## How to use

1. Open the app. Your browser asks for a user name and password; they are in the CREDENTIALS box in the app log.
2. Add an article from its link, or set up an incoming webhook for your feeds or newsletters.
3. Open Settings to make categories and outgoing webhooks.

## Before you install

readflow signs people in with the browser's own user name and password box. The admin password is made on the first start and shown in the CREDENTIALS box in the app log. To add more people, add lines to the auth/htpasswd file in the data folder (made with htpasswd -nB name) and restart the app.
