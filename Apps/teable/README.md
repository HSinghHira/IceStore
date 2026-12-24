---
site: https://teable.ai
source: https://github.com/teableio/teable
screenshots: [Grid view, Dark mode]
keywords: [no-code database, spreadsheet, airtable, kanban, forms, postgres, Airtable, Baserow, NocoDB]
services:
  - { name: Web app, path: /, icon: table }
variables:
  - name: SECRET_KEY
    group: Server
    default: ""
    description: >-
      Your own root secret. Leave it out: one is made on the first start.
      Never change it once Teable has data.
  - name: BACKEND_MAIL_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server for invites and password resets.
  - name: BACKEND_MAIL_PORT
    group: Email (SMTP)
    default: "465"
    description: >-
      Mail server port.
  - name: BACKEND_MAIL_SECURE
    group: Email (SMTP)
    default: "true"
    description: >-
      Set to false for a server without TLS from the start.
  - name: BACKEND_MAIL_SENDER
    group: Email (SMTP)
    default: ""
    description: >-
      The sender address.
  - name: BACKEND_MAIL_SENDER_NAME
    group: Email (SMTP)
    default: "Teable"
    description: >-
      The sender name.
  - name: BACKEND_MAIL_AUTH_USER
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server user name.
  - name: BACKEND_MAIL_AUTH_PASS
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server password.
  - name: BACKEND_SESSION_ORIGIN_CHECK_ENABLED
    group: Server
    default: "false"
    description: >-
      Set to true to check the browser Origin on changes, when your reverse
      proxy keeps that header.
---

# Teable

Teable is a no-code database that looks and feels like a spreadsheet, built on PostgreSQL. Make tables with rich field types, link them, and see them as grid, kanban, gallery, form or calendar, together with your team in real time. It is a self-hosted alternative to Airtable. PostgreSQL and Redis run inside this app.

## Features

- Grid, kanban, gallery, form and calendar views
- Links, lookups, rollups and formulas
- Real-time editing with others, comments and history
- Handles millions of rows on PostgreSQL
- API, webhooks and automations

## How to use

1. Open Teable from your dashboard.
2. Sign up: the first account you make is yours.
3. Make a space and a base, then add tables and fields.

## Before you install

**You must set `PUBLIC_ORIGIN` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7518`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7518`. The database, Redis, their passwords and Teable's `SECRET_KEY` are made on the first start and kept in `/DATA/AppData/teable/data`; back the whole folder up. The first start takes about five minutes while the database is set up. More settings, like email, are in the Variables tab and are added in the app settings.
