---
site: https://www.discourse.org/
source: https://github.com/discourse/discourse
keywords: [forum, community, discussion, message board, chat, Reddit]
screenshots: [Topics and chat on desktop and phone]
services:
  - { name: Forum, path: /, icon: globe }
  - { name: Admin, path: /admin, icon: server }
variables:
  - name: ADMIN_USERNAME
    group: First admin
    default: "forumadmin"
    description: >-
      The first admin's user name. Only used on the very first start.
      Discourse keeps names like admin and system for itself.
  - name: ADMIN_EMAIL
    group: First admin
    default: "admin@example.com"
    description: >-
      The first admin's email address. Only used on the very first start;
      use a real one if you want password-reset emails.
  - name: DISCOURSE_SMTP_ADDRESS
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com. Needed for sign-up
      confirmations, password resets and notifications.
  - name: DISCOURSE_SMTP_PORT
    group: Email (SMTP)
    default: "25"
    description: >-
      Your mail server's port, like 587.
  - name: DISCOURSE_SMTP_USER_NAME
    group: Email (SMTP)
    default: ""
    description: >-
      The user name for your mail server.
  - name: DISCOURSE_SMTP_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      The password for your mail server.
  - name: DISCOURSE_SMTP_ENABLE_START_TLS
    group: Email (SMTP)
    default: "true"
    description: >-
      Use STARTTLS (port 587). Set to false for a plain local relay.
  - name: DISCOURSE_SMTP_FORCE_TLS
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true for mail servers that use TLS from the start (port 465).
  - name: DISCOURSE_NOTIFICATION_EMAIL
    group: Email (SMTP)
    default: ""
    description: >-
      The sender address, like noreply@example.com. Can also be set in
      Admin > Settings.
  - name: DISCOURSE_DEVELOPER_EMAILS
    group: First admin
    default: ""
    description: >-
      Emails that become admins when they sign up (comma separated). Blank
      uses ADMIN_EMAIL.
  - name: UNICORN_WORKERS
    group: Performance
    default: "2"
    description: >-
      How many web workers run. Each needs about 250 MB of memory; raise it
      for busy forums along with the app's memory limit.
  - name: DB_SHARED_BUFFERS
    group: Performance
    default: "128MB"
    description: >-
      PostgreSQL's memory cache, like 256MB on a server with plenty of
      memory.
  - name: DISCOURSE_MAXMIND_ACCOUNT_ID
    group: Features
    default: ""
    description: >-
      MaxMind account ID, to show where sign-ins come from. Needs the
      license key too.
  - name: DISCOURSE_MAXMIND_LICENSE_KEY
    group: Features
    default: ""
    description: >-
      MaxMind license key for the location lookups.
---

# Discourse

Discourse is the open-source discussion platform used by thousands of communities. Members start topics, reply, react and chat, with notifications, trust levels and strong moderation tools. This app has Discourse with its PostgreSQL database and Redis in one container.

## Features

- Topics, categories, tags and full-text search
- Live updates, notifications, likes and bookmarks
- Built-in chat channels and direct messages
- Trust levels, flags and moderation tools that grow with your community
- Themes, plugins, single sign-on and an API
- Backups and restores from the admin page

## How to use

1. In the app settings, change `PUBLIC_URL` to your ZimaOS IP, like `http://192.168.1.20:7029`.
2. Wait for the first start (5 to 10 minutes), then open the app's logs and copy the admin login from the CREDENTIALS box.
3. Open Discourse, click Log In and sign in as that admin. The setup wizard helps you name and style the forum.
4. Add an email server in the app settings so new members can sign up.

## Before you install

Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7029` with your ZimaOS IP first: Discourse puts that address in every link and only accepts sign-ins on it, so until it is set the app only shows a page saying so. The first start takes 5 to 10 minutes. The first admin (`forumadmin`, `admin@example.com` and a password made for this install) is in the CREDENTIALS box in the app's logs and in `AppData/discourse/data/icestore/admin-password` in the Files app; change the password after signing in. Give the app at least 2 GB of memory.

Discourse needs an email server for new members (confirmation emails), password resets and notifications: add the `DISCOURSE_SMTP_*` settings from the Variables tab. For a public forum, point a reverse proxy with your domain and https at port 7029 and set `PUBLIC_URL=https://forum.example.com`.

Upstream says its `discourse/discourse` image, which this app is built on, is still experimental, and supports only its own `launcher` install. Make regular backups from Admin > Backups (they land in `AppData/discourse/data/backups`). Plugins need a rebuilt image and can't be added here. When a future update moves to a new PostgreSQL major version, the database won't start on it; restore a backup into a fresh install then.
