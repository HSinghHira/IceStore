---
site: https://mosparo.io
source: https://github.com/mosparo/mosparo
screenshots: [Project dashboard, Connection details, Box design]
keywords: [spam protection, captcha, forms, reCAPTCHA, hCaptcha, privacy, anti-spam]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: TRUSTED_PROXIES
    group: General
    default: "127.0.0.1,REMOTE_ADDR"
    description: >-
      Proxies whose X-Forwarded headers mosparo trusts.
  - name: MOSPARO_ENABLE_CRON
    group: General
    default: "1"
    description: >-
      0 turns off the cleanup job that removes old submissions.
---

# mosparo

mosparo checks what people type into your website forms against rules you set, instead of making visitors solve image puzzles. It keeps no tracking cookies and stores submissions encrypted. Your websites talk to this server through a small JavaScript box and a backend check.

## Features

- Blocks spam by checking the words, links and patterns in a form
- No image puzzles and no tracking
- Rule packages that you can share and subscribe to
- Box design that matches your website
- Many projects, each with its own keys and hosts
- Statistics, submissions view and delays or blocks for abusive visitors
- Plugins for WordPress, Drupal, Craft, Laravel, Symfony and more
- SQLite inside; MySQL or PostgreSQL if you prefer

## How to use

1. Open mosparo and follow the setup. Choose SQLite as the database.
2. Name your mosparo and create your user.
3. Create a project, add your website host and copy the keys into your website or its plugin.

## Before you install

Open mosparo right after installing and finish its setup: whoever does the setup first creates the admin user. Choose SQLite as the database unless you have your own MySQL or PostgreSQL.
