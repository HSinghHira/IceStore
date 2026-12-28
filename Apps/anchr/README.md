---
site: https://anchr.io
source: https://github.com/muety/anchr
keywords: [bookmarks, link shortener, image hosting, short links, Pocket, Bitly, Imgur]
variables:
  - name: ANCHR_VERIFY_USERS
    group: Accounts
    default: "false"
    description: >-
      true makes new users confirm their email address (needs the mail settings).
  - name: ANCHR_CHECK_LINKS
    group: Features
    default: "false"
    description: >-
      true checks saved bookmarks for dead links now and then.
  - name: ANCHR_LINKCHECK_UPDATE_CRON
    group: Features
    default: ""
    description: >-
      When the dead link check runs, as a cron line.
  - name: ANCHR_EXPOSE_METRICS
    group: Features
    default: "false"
    description: >-
      true serves Prometheus metrics at /api/metrics.
  - name: ANCHR_GOOGLE_API_KEY
    group: Features
    default: ""
    description: >-
      Google Safe Browsing API key, to check short link targets.
  - name: ANCHR_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for sign-up and password emails.
  - name: ANCHR_SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Port of the mail server.
  - name: ANCHR_SMTP_USER
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: ANCHR_SMTP_PASS
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: ANCHR_SMTP_TLS
    group: Email
    default: "false"
    description: >-
      true for a TLS connection (port 465). Leave false for STARTTLS.
  - name: ANCHR_MAIL_SENDER
    group: Email
    default: ""
    description: >-
      Sender address for emails.
  - name: ANCHR_TELEGRAM_BOT_TOKEN
    group: Telegram
    default: ""
    description: >-
      Token of your Telegram bot, to save links and images by chat.
  - name: ANCHR_GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client ID for Google sign-in.
  - name: ANCHR_GOOGLE_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client secret.
  - name: ANCHR_SECRET
    group: Security
    default: ""
    description: >-
      Secret that signs sign-in tokens. Blank uses the one made on the first
      start.
---

# Anchr

Anchr is a small toolbox for everyday web work. Keep bookmarks in collections and search them, make short links, and upload images to share them, from the web page, the browser extension or the Telegram bot. Images can be encrypted in the browser before upload, so only people with the link can see them.

## Features

- Bookmark collections with search
- Short links
- Image uploads with optional browser-side encryption
- Browser extension and Telegram bot
- Checks bookmarks for dead links
- Accounts with email and password

## How to use

1. Set ANCHR_PUBLIC_URL to http://<your ZimaOS IP>:8489 in the app settings.
2. Open Anchr and sign up with your email and a password.
3. Add bookmarks to a collection, make short links or upload images.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in ANCHR_PUBLIC_URL with your ZimaOS IP address before you install, or short links and image links point to a wrong address. Make your own account first, then set ANCHR_ALLOW_SIGNUP to false if nobody else should sign up.
