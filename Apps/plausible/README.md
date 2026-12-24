---
site: https://plausible.io
source: https://github.com/plausible/analytics
screenshots: [Dashboard, Goal conversions]
keywords: [analytics, web analytics, privacy, statistics, visitors, Google Analytics, Matomo, Umami]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DISABLE_REGISTRATION
    group: Accounts
    default: "invite_only"
    description: >-
      Who can sign up after the first account. true, false or invite_only.
  - name: ENABLE_EMAIL_VERIFICATION
    group: Accounts
    default: "false"
    description: >-
      Set to true to make new accounts confirm their email.
  - name: MAILER_EMAIL
    group: Email
    default: ""
    description: >-
      Address the emails come from.
  - name: MAILER_NAME
    group: Email
    default: ""
    description: >-
      Name the emails come from.
  - name: SMTP_HOST_ADDR
    group: Email
    default: ""
    description: >-
      SMTP server.
  - name: SMTP_HOST_PORT
    group: Email
    default: "25"
    description: >-
      SMTP port.
  - name: SMTP_USER_NAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SMTP_USER_PWD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SMTP_HOST_SSL_ENABLED
    group: Email
    default: "false"
    description: >-
      Set to true for SSL from the start.
  - name: GOOGLE_CLIENT_ID
    group: Google
    default: ""
    description: >-
      For the Search Console and Google Analytics import.
  - name: GOOGLE_CLIENT_SECRET
    group: Google
    default: ""
    description: >-
      For the Search Console and Google Analytics import.
  - name: MAXMIND_LICENSE_KEY
    group: Location
    default: ""
    description: >-
      Free MaxMind key for city-level locations. Without it Plausible shows countries.
  - name: MAXMIND_EDITION
    group: Location
    default: "GeoLite2-City"
    description: >-
      Which MaxMind database to download.
  - name: LOG_LEVEL
    group: Server
    default: "warning"
    description: >-
      How much Plausible writes to the log.
---

# Plausible Analytics

Plausible is a light, open source alternative to Google Analytics. It counts visits without cookies and without collecting personal data, and shows everything on one clear page. PostgreSQL and ClickHouse run inside the app.

## Features

- One simple dashboard for each website
- No cookies and no personal data, so no cookie banner
- Tracking script under 1 KB
- Goals, funnels, custom events and UTM campaigns
- Shared links, email reports and a stats API

## How to use

1. Set BASE_URL to your ZimaOS address before you install.
2. Open Plausible and make your account. The first account is the owner.
3. Add a website and paste the small script into its pages.

## Before you install

**You must set `BASE_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7787`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7787`. The first account you make is the owner. PostgreSQL and ClickHouse run inside the app, so give it at least 2 GB of memory. To count visitors of public websites, put Plausible behind a domain with HTTPS and set `BASE_URL` to that address.
