---
site: https://misago-project.org/
source: https://github.com/rafalp/Misago
screenshots: [Thread list, A thread]
keywords: [forum, community, discussion, message board, threads, Discourse, phpBB, NodeBB, Flarum]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: EMAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server. Without it emails (sign-up confirmations, password resets) are only written to the app's log.
  - name: EMAIL_PORT
    group: Email
    default: "587"
    description: >-
      SMTP port.
  - name: EMAIL_HOST_USER
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: EMAIL_HOST_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: EMAIL_USE_TLS
    group: Email
    default: "true"
    description: >-
      true to use STARTTLS.
  - name: EMAIL_USE_SSL
    group: Email
    default: "false"
    description: >-
      true to use SSL (port 465) instead.
  - name: DEFAULT_FROM_EMAIL
    group: Email
    default: "Forums <noreply@example.com>"
    description: >-
      Sender of the forum's emails.
  - name: LANGUAGE_CODE
    group: Forum
    default: "en-us"
    description: >-
      Language of the forum, like de, fr or pl.
  - name: WEB_WORKERS
    group: Advanced
    default: "3"
    description: >-
      Number of web server processes.
  - name: LOG_LEVEL
    group: Advanced
    default: "WARNING"
    description: >-
      Log detail: DEBUG, INFO, WARNING or ERROR.
---

# Misago

Misago is an open source forum built with Python and React. It has categories and threads, replies with a rich editor, likes, polls, attachments, private threads, notifications, user profiles and ranks, and strong moderation tools, all in a fast, modern interface that works well on phones. PostgreSQL, Redis and a background worker run inside the app.

## Features

- Categories, threads and replies with a rich editor
- Private threads between members
- Likes, polls, attachments and mentions
- Notifications and watched threads
- Profiles, ranks, avatars and a top posters list
- Moderation tools, bans and an admin control panel

## How to use

1. Set PUBLIC_URL to the address you open Misago at, like http://[ZIMAOS-IP-ADDRESS]:7537, before you install.
2. After the first start, open the app's log and find the CREDENTIALS box with the admin user name and password.
3. Sign in, open the admin control panel at /admincp/ to name your forum and add categories, then start the first thread.

## Before you install

Set `PUBLIC_URL` to the address you open Misago at, like `http://[ZIMAOS-IP-ADDRESS]:7537`, with your ZimaOS address in it: sign-in forms are checked against it, and links in emails use it. The admin user name and a password made for your install are in the CREDENTIALS box in the app's log. Without the `EMAIL_` variables, emails such as sign-up confirmations are only written to the log, so set them before others register. Behind a reverse proxy with https, set `PUBLIC_URL` to that `https://` address.
