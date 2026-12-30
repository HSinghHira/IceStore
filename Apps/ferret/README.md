---
source: https://github.com/ferret-project/ferret
screenshots: [Home, places and maintenance, Dark theme]
keywords: [home inventory, household, receipts, warranty, QR labels, insurance, Homebox, Sortly]
variables:
  - name: TRUSTED_ORIGINS
    group: Sign-in
    default: ""
    description: >-
      Other addresses you open Ferret at besides PUBLIC_URL, comma
      separated.
  - name: TRUSTED_PROXIES
    group: Sign-in
    default: ""
    description: >-
      The addresses of reverse proxies in front of Ferret, comma
      separated.
  - name: OIDC_ISSUER
    group: Single sign-on
    default: ""
    description: >-
      The address of your OpenID Connect provider, like Authelia
      or Pocket ID.
  - name: OIDC_CLIENT_ID
    group: Single sign-on
    default: ""
    description: >-
      The client ID registered at your provider.
  - name: OIDC_CLIENT_SECRET
    group: Single sign-on
    default: ""
    description: >-
      The client secret from your provider.
  - name: OIDC_NAME
    group: Single sign-on
    default: ""
    description: >-
      The name shown on the sign-in button.
  - name: MAX_UPLOAD_MB
    group: Files
    default: "25"
    description: >-
      Largest upload accepted, in MB.
  - name: BACKUP_HOUR
    group: Backups
    default: "3"
    description: >-
      The hour of the night the backup runs.
  - name: BACKUP_KEEP
    group: Backups
    default: "14"
    description: >-
      How many nightly backups to keep.
  - name: MAIL_URL
    group: Email
    default: ""
    description: >-
      An SMTP address for sending mail. New accounts after the
      first must confirm their email.
  - name: VISION_URL
    group: AI
    default: ""
    description: >-
      Address of an OpenAI-compatible model server, like Ollama,
      for photo analysis.
  - name: VISION_MODEL
    group: AI
    default: ""
    description: >-
      The vision model to use, like qwen3-vl:8b.
  - name: EMBED_MODEL
    group: AI
    default: ""
    description: >-
      The embedding model to use for search.
---

# Ferret

Ferret is a home inventory you run yourself. Keep your properties, rooms and boxes and the things in them with photos, receipts and manuals, plus warranties, maintenance and stock, shared with the people you live with. When you need something, Ferret tells you where it is.

## Features

- Rooms, boxes and items with photos, prices, receipts and manuals
- QR labels for boxes and shelves, scan one to see what is inside
- Warranties, maintenance schedules, stock and a shopping list
- Remember what you lent and to whom
- Insurance report ready to print
- Optional AI photo analysis with Ollama or any OpenAI-style server

## How to use

1. Set PUBLIC_URL to http://[ZIMAOS-IP-ADDRESS]:8453 with your ZimaOS IP address before you install.
2. Open http://[ZIMAOS-IP-ADDRESS]:8453 in your browser.
3. Make the first account. It becomes the server admin.
4. Open Settings, Server, Keys and save a key file somewhere safe, away from the server.

## Before you install

Before you install, change PUBLIC_URL: put your ZimaOS IP address in place of [ZIMAOS-IP-ADDRESS]. Ferret only lets you sign in from that address. The first account you make is the admin. Make it right after you install. Ferret makes its own secret keys and keeps them in the data folder. Save a key file from Settings, Server, Keys. Without it your uploaded files can not be read if the data folder is lost. More settings are in the Variables tab; add them in the app settings.
