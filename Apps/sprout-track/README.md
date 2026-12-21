---
site: https://www.sprout-track.com
source: https://github.com/Oak-and-Sprout/sprout-track
keywords: [baby tracker, baby, feeding, sleep, diapers, parenting, family]
screenshots: [Daily log, Calendar]
services:
  - { name: Sprout Track, path: /, icon: globe }
  - { name: Family Manager, path: /family-manager, icon: server }
variables:
  - name: APP_URL
    group: Notifications
    default: ""
    description: >-
      The full address of the app, like https://baby.example.com, used for push
      notifications.
  - name: HOOKS_RATE_LIMIT_READS_PER_MINUTE
    group: Webhook API
    default: "60"
    description: >-
      Most read requests per minute for each API key.
  - name: HOOKS_RATE_LIMIT_WRITES_PER_MINUTE
    group: Webhook API
    default: "30"
    description: >-
      Most write requests per minute for each API key.
---

# Sprout Track

Sprout Track is a baby tracker for parents and caretakers. Log sleep, feeds, diapers, baths, medicine and milestones from any phone, and see the day at a glance. Grandparents and babysitters get their own PIN.

## Features

- Log sleep, feeding, diapers, baths, growth, medicine, activities and milestones
- Daily dashboard, calendar, reports and growth charts
- A PIN for every caretaker, and several babies or families
- Nursery mode with big buttons for night time, plus dark mode
- Install it on a phone home screen; export your data
- Webhook API for Home Assistant, Grafana and NFC tags

## How to use

1. Open the app. The setup wizard asks for your family name, a PIN and your baby's details.
2. Sign in with that PIN and start logging.
3. Change the admin password at `http://[ZIMAOS-IP-ADDRESS]:7320/family-manager` (it starts as `admin`).

## Before you install

Nothing needs to be set first. Open `http://[ZIMAOS-IP-ADDRESS]:7320` after install and follow the setup wizard. The Family Manager at `http://[ZIMAOS-IP-ADDRESS]:7320/family-manager` starts with the well-known password `admin`; change it right away. Sprout Track makes its own secrets on first start and keeps them in `/DATA/AppData/sprout-track/env`; back that folder up together with `db`, or sign-ins and saved documents stop working after a restore. Push notifications need https (a reverse proxy or tunnel). The notification address and webhook limits are in the Variables tab and are added in the app settings. Sign-in lengths (`AUTH_LIFE`, `REFRESH_TOKEN_LIFE`) and `COOKIE_SECURE` are kept in `/DATA/AppData/sprout-track/env/.env` instead: edit them there with the Files app and restart the app. The first start takes about a minute while the database is set up.
