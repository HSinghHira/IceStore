---
site: https://matomo.org/
source: https://github.com/matomo-org/matomo
keywords: [web analytics, analytics, privacy, website stats, tracking, Google Analytics]
screenshots: [Dashboard, Visitor log]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: MATOMO_DATABASE_TABLES_PREFIX
    group: Database
    default: "matomo_"
    description: >-
      Table name prefix. Only change it before installing.
  - name: PHP_MEMORY_LIMIT
    group: Advanced
    default: ""
    description: >-
      PHP memory limit, like 512M, for big sites.
---

# Matomo

Matomo is web analytics you host yourself. See visitors, pages, referrers, goals, campaigns and e-commerce for all your websites, with no data sent to anyone else and privacy features for GDPR. MariaDB is built in, so it is one container with nothing else to set up.

## Features

- Visitors, pages, referrers, devices and locations
- Goals, funnels, campaigns and e-commerce
- Real-time view and custom dashboards
- Privacy tools - IP anonymising, cookieless tracking, opt-out
- Import from Google Analytics, plugins and an API

## How to use

1. Open Matomo right away and click through the installer. The database step is filled in.
2. Make your super user and add your first website.
3. Paste the tracking code into your website.

## Before you install

The first visit runs Matomo's installer. The database is already connected, so just click through, then make your super user right away.

Websites you track need to reach this server. For public websites, put Matomo behind a domain with https (a reverse proxy or tunnel).

Matomo's config and plugins live in /DATA/AppData/matomo/html, the data in /DATA/AppData/matomo/icestore. Back up both.
