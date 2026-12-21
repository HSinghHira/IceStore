---
source: https://github.com/wallabag/wallabag
keywords: [read later, articles, bookmarks, offline reading, Pocket, Instapaper]
screenshots: [Unread articles]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: WALLABAG_PASSWORD
    group: Sign-in
    default: "(made for you)"
    description: >-
      Password for the user wallabag, set once on the first
      start. Blank means one is made and printed in the log.
  - name: SYMFONY__ENV__FOSUSER_REGISTRATION
    group: Sign-in
    default: "false"
    description: >-
      true lets people make their own account.
  - name: SYMFONY__ENV__SERVER_NAME
    group: Look
    default: "Your wallabag instance"
    description: >-
      Name of this wallabag.
  - name: SYMFONY__ENV__MAILER_DSN
    group: Email
    default: "smtp://127.0.0.1"
    description: >-
      How to send email, for example
      smtp://user:pass@smtp.example.com:587.
  - name: SYMFONY__ENV__FROM_EMAIL
    group: Email
    default: "wallabag@example.com"
    description: >-
      Sender address for emails.
  - name: SYMFONY__ENV__SECRET
    group: Advanced
    default: "(made for you)"
    description: >-
      App secret. Blank means one is made and kept.
---

# wallabag

wallabag is a self-hosted read-it-later app. Save any web page with the browser extension, bookmarklet or phone app, and wallabag keeps a clean copy of the article text and images, without ads or menus, so you can read it later on any device, even offline. Tag, star and archive articles, search them, annotate them, and export them as EPUB, PDF and more.

## Features

- Save articles from browser extensions and phone apps
- Clean reading view without ads
- Tags, stars, archive and search
- Annotations
- Export to EPUB, PDF, CSV and more
- Import from Pocket, Instapaper and others

## How to use

1. Open the app and sign in as wallabag with the password from the app log.
2. Install the wallabag browser extension or phone app and point it at this address.
3. Save an article and read it later.

## Before you install


