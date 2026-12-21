---
site: https://www.halo.run/
source: https://github.com/halo-dev/halo
keywords: [blog, website builder, cms, website, WordPress]
screenshots: [Console dashboard]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: JVM_OPTS
    group: Advanced
    default: ""
    description: >-
      Java options, like -Xmx512m to cap memory.
  - name: HALO_EXTERNAL_URL
    group: General
    default: ""
    description: >-
      Your site's public address, like https://blog.example.com, for
      links in feeds and emails.
---

# Halo

Halo is an open-source website and blog builder. Write posts and pages in a rich editor, choose a theme, and extend it with plugins for comments, search, photos, links and more. The first visit sets up your site and admin account.

## Features

- Rich editor for posts and pages, with Markdown
- Themes and an app store with plugins
- Comments, search, menus, attachments and categories
- Several users with roles
- Backups and restore in the console

## How to use

1. Open Halo right away and set up your site and admin account.
2. Go to /console to write your first post.
3. Pick a theme and plugins in the app store.

## Before you install

The first visit runs Halo's setup; make your admin account right away.

Halo uses its built-in database by default; everything lives in /DATA/AppData/halo/data.
