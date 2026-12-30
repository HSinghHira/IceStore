---
site: https://linkbreeze.omnirise.dev
source: https://github.com/OmniRise/LinkBreeze
screenshots: [Dashboard, Public page, Links, Themes]
keywords: [link in bio, Linktree, LittleLink, bio page, profile, analytics, social links]
variables:
  - name: EXTRA_SCRIPT_SRC
    group: Analytics
    default: ""
    description: >-
      Analytics domains to allow such as plausible.io and
      umami.is.
  - name: LINKBREEZE_PRIMARY_HOST
    group: Domains
    default: ""
    description: >-
      The host your admin page lives on. Other hosts get a 404 for
      admin pages.
  - name: LINKBREEZE_TRUST_X_FORWARDED_FOR
    group: Proxy
    default: "false"
    description: >-
      Set to true behind a reverse proxy you control.
  - name: LINKBREEZE_TRUST_X_FORWARDED_HOST
    group: Proxy
    default: "false"
    description: >-
      Set to true behind a proxy that overwrites X-Forwarded-Host.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Client secret for OIDC single sign-on. The rest is set in
      Settings.
  - name: BACKUP_MIN_FREE_MB
    group: Backups
    default: "50"
    description: >-
      Skip backups when free space drops below this many MB.
---

# LinkBreeze

LinkBreeze is a self-hosted link-in-bio page, like Linktree. Add your links, social icons, videos and contact card, pick a theme, and share one address. The admin page shows views, clicks, referrers and devices without cookies, and one install can run several pages, each on its own domain if you like.

## Features

- Links with scheduling, embeds for YouTube and Spotify, and drag to reorder
- Eleven themes with full control of colors, fonts and effects
- Cookie-free analytics for views, clicks, referrers, devices and countries
- QR codes, a contact card and optional wallet passes
- Several pages, custom domains and more than one admin
- Scheduled backups, an API and OIDC sign-in

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8605 in your browser.
2. Follow the setup wizard to make your admin account and first page.
3. Add your links and pick a theme.
4. Share your page address, or point a domain at it with a reverse proxy.

## Before you install

The first person to open the page makes the admin account, so finish the setup wizard right after you install. More settings are in the Variables tab; add them in the app settings.
