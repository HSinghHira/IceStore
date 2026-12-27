---
site: https://www.hortusfox.com
source: https://github.com/danielbrendel/hortusfox-web
screenshots: [The dashboard with plants that need attention and overdue tasks]
keywords: [plants, garden, houseplants, greenhouse, plant care, watering, gardening]
variables:
  - name: APP_ADMIN_EMAIL
    group: First admin
    default: "admin@hortusfox.local"
    description: >-
      The first admin's email. Only used while HortusFox has no admin.
  - name: APP_ADMIN_PASSWORD
    group: First admin
    default: ""
    description: >-
      The first admin's password. Leave it out to use the one made on
      first start, shown in the CREDENTIALS box.
  - name: APP_LANG
    group: App
    default: ""
    description: >-
      Language: en, de, es, fr, nl, da, no, pl, pt and more. Default en.
  - name: APP_WORKSPACE
    group: App
    default: ""
    description: >-
      The name of your workspace, set on first start. Default My
      workspace.
  - name: APP_TIMEZONE
    group: App
    default: ""
    description: >-
      Your time zone, like Europe/Berlin. Leave it out to use your ZimaOS
      time zone.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, to send task reminders and password resets.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      Your mail server's port. Default 587.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Your mail server login.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Your mail server password.
  - name: SMTP_FROMADDRESS
    group: Email
    default: ""
    description: >-
      The sender address of the emails.
---

# HortusFox

HortusFox keeps track of every plant in your home and garden. Sort them by location, log watering, repotting and fertilizing, add photos and notes, get reminders for tasks, and share it all with everyone in your household, with a chat, a calendar and the weather where you live.

## Features

- Plants by location with photos, notes, health state and custom attributes
- Tasks with due dates and reminders, and a calendar
- Inventory for pots, soil, fertilizer and tools
- Several users in one household, with a chat and a history log
- Weather for your town, search, themes and many languages
- Backups and imports from the admin area, and an API

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open HortusFox from the your dashboard and sign in with that email and password.
3. Add your locations, then your first plant.
4. Change the admin's email and password in your profile.

## Before you install

HortusFox makes its first admin on first start: the email is `admin@hortusfox.local` and the password is shown in the app's logs in the box marked CREDENTIALS (also saved in `/DATA/AppData/hortusfox/data/secrets.env`). Change both in your profile once you are in. The first start takes about a minute.
