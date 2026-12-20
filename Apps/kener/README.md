---
site: https://kener.ing/
source: https://github.com/rajnandan1/kener
keywords: [status page, uptime monitor, monitoring, incidents, Statuspage]
screenshots: [Monitor uptime and latency]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: KENER_BASE_PATH
    group: General
    default: ""
    description: >-
      Serve Kener under a path, like /status. Must match how you
      open it.
  - name: DATABASE_URL
    group: Database
    default: ""
    description: >-
      An outside PostgreSQL or MySQL database, like
      postgresql://user:pass@host:5432/kener. Empty uses the
      built-in SQLite file.
  - name: RESEND_API_KEY
    group: Email
    default: ""
    description: >-
      A Resend API key, to send alert and sign-in emails.
  - name: RESEND_SENDER_EMAIL
    group: Email
    default: ""
    description: >-
      Who the Resend emails come from.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, for emails without Resend.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      The mail server user name.
  - name: SMTP_PASS
    group: Email
    default: ""
    description: >-
      The mail server password.
  - name: SMTP_SENDER
    group: Email
    default: ""
    description: >-
      Who the emails come from.
  - name: SMTP_SECURE
    group: Email
    default: "false"
    description: >-
      Set true for SSL on port 465.
  - name: KENER_FORCE_LOCAL_LOGIN
    group: Sign-in
    default: ""
    description: >-
      Set true to always show the email and password form.
  - name: REDIS_URL
    group: Advanced
    default: ""
    description: >-
      An outside Redis. Empty uses the one inside the container.
  - name: KENER_SECRET_KEY
    group: Advanced
    default: ""
    description: >-
      Empty uses the one made on first start.
---

# Kener

Kener is a status page for your websites and services. It checks them for you (HTTP, ping, TCP, DNS, SSL and more), shows uptime bars and response times, and lets you post incidents and planned maintenance. Redis is built in, so it is one container with nothing else to set up.

## Features

- Monitors for HTTP APIs, ping, TCP, DNS, SSL certificates and more
- Uptime bars, response time charts and badges
- Incidents and maintenance windows with updates
- Email, webhook, Slack and Discord alerts
- Many languages, themes and a custom domain

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in ORIGIN with your ZimaOS IP.
2. Open Kener right away and make the admin account.
3. Add monitors in the admin area and share the status page.

## Before you install

Kener only accepts sign-in from the address in ORIGIN. Replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP before you install, and change it if you later use a domain.

The first visit makes the admin account, so do it right after installing.
