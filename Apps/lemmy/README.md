---
site: https://join-lemmy.org
source: https://github.com/LemmyNet/lemmy
screenshots: [Front page]
keywords: [forum, link aggregator, communities, discussion, fediverse, Reddit, Hacker News]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: LEMMY_SMTP_SERVER
    group: Email
    default: ""
    description: >-
      SMTP server and port, like smtp.example.com:587, for sign-up and password emails.
  - name: LEMMY_SMTP_LOGIN
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: LEMMY_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: LEMMY_SMTP_FROM
    group: Email
    default: ""
    description: >-
      Address emails come from, like noreply@example.com.
  - name: LEMMY_SMTP_TLS
    group: Email
    default: "starttls"
    description: >-
      none, tls or starttls.
  - name: RUST_LOG
    group: Server
    default: "warn"
    description: >-
      How much the Lemmy server writes to the log.
---

# Lemmy

Lemmy is a discussion site you run yourself, like Reddit. Make communities, share links and posts, vote and comment. It is part of the fediverse, so with a real domain it can talk to thousands of other Lemmy and Mastodon servers. PostgreSQL and the image server (pict-rs) run inside the app.

## Features

- Communities with posts, links, images and threaded comments
- Voting, sorting by hot, new and top
- Moderation tools, reports and admin settings
- Federation with other Lemmy servers and the fediverse (needs a domain with HTTPS)
- Phone apps like Jerboa and Voyager

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Open Lemmy and sign in with the admin user from the app log.
3. Make your first community.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7801`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. Lemmy stores this address in every post and account, so pick it before the first start. Federation with other servers needs a real domain with HTTPS in front of the port, with `PUBLIC_URL` set to it from the start.
