---
site: https://flarum.org
source: https://github.com/flarum/flarum
screenshots: [Discussions]
keywords: [forum, community, discussion, message board, Discourse, phpBB, NodeBB]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: FLARUM_FORUM_TITLE
    group: Forum
    default: "Flarum Dockerized"
    description: >-
      Name of the forum, used only on the first install.
  - name: UPLOAD_MAX_SIZE
    group: Server
    default: "16M"
    description: >-
      Largest upload.
  - name: MEMORY_LIMIT
    group: Server
    default: "256M"
    description: >-
      PHP memory limit.
  - name: FLARUM_DEBUG
    group: Server
    default: "false"
    description: >-
      Set to true to show errors while you troubleshoot.
---

# Flarum

Flarum is simple, fast forum software. Discussions update live, it works well on phones, and extensions add tags, mentions, likes, emoji, moderation tools and more. MariaDB runs inside the app.

## Features

- Fast discussion list with live updates
- Tags, mentions, likes and notifications
- Works well on phones
- Hundreds of extensions and themes
- Moderation tools, groups and permissions

## How to use

1. Set FLARUM_BASE_URL to your ZimaOS address before you install.
2. Open Flarum from your dashboard and sign in as flarum with the password flarum.
3. Change the password, then set up tags and extensions in the admin page.

## Before you install

**You must set `FLARUM_BASE_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7784`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7784`. The first sign-in is **flarum** with the password **flarum**: change it straight away. MariaDB runs inside the app.
