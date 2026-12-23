---
site: https://artalk.js.org
source: https://github.com/ArtalkJS/Artalk
screenshots: [Comment box, Dashboard users, Messages, Settings]
keywords: [comments, blog, comment system, Disqus, Twikoo, website, moderation]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ATK_SITE_DEFAULT
    group: Site
    default: "Default Site"
    description: >-
      The name of your first site.
  - name: ATK_SITE_URL
    group: Site
    default: ""
    description: >-
      The address of your blog or site.
  - name: ATK_TRUSTED_DOMAINS
    group: Site
    default: ""
    description: >-
      Sites allowed to use this server, space separated, like
      https://blog.example.com.
  - name: ATK_LOCALE
    group: Look
    default: "en"
    description: >-
      The language of the dashboard and emails.
  - name: ATK_TIMEZONE
    group: Look
    default: "Asia/Shanghai"
    description: >-
      The time zone for dates, like Europe/Berlin.
  - name: ATK_MODERATOR_PENDING_DEFAULT
    group: Moderation
    default: "false"
    description: >-
      true holds every new comment until you approve it.
  - name: ATK_DEBUG
    group: Logs
    default: "false"
    description: >-
      true writes more to the log.
---

# Artalk

Artalk is a comment system you host yourself. Add a small script to your blog or site, and visitors can leave comments, reply and vote. You read and moderate them in the Artalk dashboard.

## Features

- A light comment box for any site
- Replies, votes, emoji and Markdown
- Sign-in with email or social accounts
- Spam checks and moderation
- Email and chat notifications
- Import from Disqus, Twikoo and others

## How to use

1. Open Artalk from the your dashboard.
2. Sign in with the admin email and password you typed.
3. Add the Artalk script to your site with the address of this server.

## Before you install

Type the admin email and password in `ATK_ADMIN_USERS_0_EMAIL` and `ATK_ADMIN_USERS_0_PASSWORD` first; you sign in with them. Set `ATK_TRUSTED_DOMAINS` to your site so its comment box can reach the server.
