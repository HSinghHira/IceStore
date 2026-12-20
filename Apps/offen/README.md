---
source: https://github.com/offen/offen
keywords: [web analytics, analytics, privacy, website stats, Google Analytics]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: OFFEN_APP_RETENTION
    group: Data
    default: "6months"
    description: >-
      How long usage data is kept: 6months, 12weeks, 4weeks
      and so on.
  - name: OFFEN_APP_LOCALE
    group: Data
    default: "en"
    description: >-
      Language of the consent banner and Auditorium: en, de,
      fr, es, pt, vi.
  - name: OFFEN_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for invites and password resets.
  - name: OFFEN_SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: OFFEN_SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: OFFEN_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: OFFEN_SMTP_SENDER
    group: Email
    default: "no-reply@offen.dev"
    description: >-
      From address for emails.
  - name: OFFEN_SERVER_REVERSEPROXY
    group: Advanced
    default: "false"
    description: >-
      Set true behind a reverse proxy so visitor addresses are
      read from it.
  - name: OFFEN_APP_LOGLEVEL
    group: Advanced
    default: "info"
    description: >-
      Log detail: debug, info, warn, error.
  - name: OFFEN_SECRET
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that signs sign-ins. Blank means one is made and
      kept.
---

# Offen

Offen Fair Web Analytics counts visits to your websites without selling anyone out. Visitors must opt in, every collected record is encrypted end to end, and visitors can see, export and delete their own data in their own Auditorium. You get page views, referrers, campaigns, bounce rate and more in a clear dashboard.

## Features

- Opt-in only, no cookies without consent
- End-to-end encrypted usage data
- Visitors can see and delete their own data
- Page views, referrers, campaigns and devices
- Several sites per account and team members
- Data kept for 6 months by default

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7226/setup/ once and make your account.
2. Copy the tracking snippet into your website.
3. Sign in at /login/ to see your numbers.

## Before you install

Websites you track must reach this address. For public sites, put Offen behind a reverse proxy with your domain and HTTPS.
