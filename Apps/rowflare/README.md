---
site: https://rowflare.com
source: https://github.com/rowflare-oss/rowflare
screenshots: [Grid, Kanban, Workspace]
keywords: [Airtable, database, spreadsheet, no-code, kanban, NocoDB, Baserow, forms]
variables:
  - name: SECRET_KEY
    group: Security
    default: ""
    description: >-
      A long secret of your own that encrypts saved AI and mail
      keys. Without it those keys can not be saved.
  - name: APP_URL
    group: Address
    default: ""
    description: >-
      The public address of the server for links in emails.
  - name: ALLOW_SIGNUP
    group: Sign-up
    default: "false"
    description: >-
      Set true to let anyone who reaches the server make an
      account.
  - name: MAIL_PROVIDER
    group: Email
    default: ""
    description: >-
      smtp or resend for account emails.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Your mail server port.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Your mail user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Your mail password.
  - name: MAIL_FROM
    group: Email
    default: ""
    description: >-
      The sender address for account emails.
---

# Rowflare

Rowflare is an open source alternative to Airtable. Build bases of your own with grid, kanban, calendar, timeline, gallery and form views, formulas that work like Airtable's, automations, a REST API and an MCP server for AI helpers. Each base keeps its own SQLite database on your server.

## Features

- Grid, kanban, calendar, timeline, gallery and form views
- Formulas that work like Airtable's
- Links, lookups and rollups between tables
- Automations and an hourly schedule
- A REST API and an MCP server
- Invite people to your workspace

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8661 in your browser.
2. Sign up right away. The first account owns the server and others join by invite.

## Before you install

Make your account right after the install. Until then anyone on your network who opens the page could make it. To save AI or mail keys in the app, set SECRET_KEY to a long secret of your own in the app settings. More settings are in the Variables tab; add them in the app settings.
