---
site: https://operational.co/
source: https://github.com/operational-co/operational.co
screenshots: [Event feed, Feed on desktop and phone]
keywords: [events, notifications, push, webhooks, monitoring, cron jobs, alerts, LogSnag]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ADMIN_EMAIL
    group: Email
    default: ""
    description: >-
      The sender address for emails from Operational.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      The mail server port.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: RESEND
    group: Email
    default: ""
    description: >-
      A Resend API key
  - name: VAPID_EMAIL
    group: Push
    default: ""
    description: >-
      The contact email sent with push alerts.
  - name: REMOVE_EVENTS_AFTER
    group: Events
    default: "365"
    description: >-
      Days to keep events before they are deleted.
  - name: REMOVE_TEST_EVENTS_AFTER
    group: Events
    default: "7"
    description: >-
      Days to keep test events before they are deleted.
---

# Operational

Operational is an event tracker for your own apps and scripts. Send an event from your code, a cron job or a webhook, and it shows up in a live feed, with buttons, JSON and push alerts to your phone. MariaDB runs inside this one app.

## Features

- Live feed of events from your apps
- Send events from code, scripts, cron jobs or webhooks
- Push alerts to your phone and browser
- Action buttons that call back into your app
- Many projects and team members

## How to use

1. Open the app and make the first account.
2. Make an API key in the app settings.
3. Send an event: POST it to http://[ZIMAOS-IP-ADDRESS]:7823/api/v1/log with your key.

## Before you install

Browsers only allow push alerts on an HTTPS address. The event feed works on your home network; for push alerts on your phone, put Operational behind a reverse proxy with your domain and set APP_URL to it.
