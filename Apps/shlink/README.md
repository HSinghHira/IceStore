---
site: https://shlink.io
source: https://github.com/shlinkio/shlink
screenshots: [Overview, Short links]
keywords: [url shortener, short links, redirects, analytics, QR codes, Bitly, YOURLS]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: GEOLITE_LICENSE_KEY
    group: Stats
    default: ""
    description: >-
      A free MaxMind license key. Turns on visit locations.
  - name: DEFAULT_SHORT_CODES_LENGTH
    group: Links
    default: "5"
    description: >-
      How many characters new short codes have.
  - name: SHORT_URL_MODE
    group: Links
    default: "strict"
    description: >-
      loose makes short codes case-insensitive.
  - name: DEFAULT_BASE_URL_REDIRECT
    group: Redirects
    default: ""
    description: >-
      Where the bare short link address sends people.
  - name: DEFAULT_INVALID_SHORT_URL_REDIRECT
    group: Redirects
    default: ""
    description: >-
      Where an unknown short code sends people.
  - name: DEFAULT_REGULAR_404_REDIRECT
    group: Redirects
    default: ""
    description: >-
      Where other missing pages send people.
  - name: ANONYMIZE_REMOTE_ADDR
    group: Stats
    default: "true"
    description: >-
      false keeps the full visitor IP address.
  - name: DISABLE_TRACKING
    group: Stats
    default: "false"
    description: >-
      true stops recording visits.
  - name: DB_DRIVER
    group: Database
    default: "sqlite"
    description: >-
      mysql, maria, postgres or mssql uses your own database server. Set
      DB_HOST, DB_NAME, DB_USER and DB_PASSWORD too.
---

# Shlink

Shlink is a self-hosted URL shortener. Make short links with your own slugs and tags, see who visited them and from where, and manage everything from the web app or its REST API. The web app comes in the same container, already connected.

## Features

- Short links with custom slugs, tags and titles
- Visit stats with referrers, browsers and charts
- Expiry dates and visit limits
- QR codes for every link
- Several domains
- REST API and a CLI
- Redirect rules by device, language or query
- The web app is included and already connected

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in PUBLIC_URL with your ZimaOS IP address.
2. Open Shlink. It sends you to the web app; click Shlink there.
3. Make your first short link under Create short URL.

## Before you install

Set PUBLIC_URL to http://[ZIMAOS-IP-ADDRESS]:7435 with your ZimaOS IP address. Short links are made with it. The web app on port 7436 is already connected. Anyone who can open it can manage your links, so keep it on your home network.
