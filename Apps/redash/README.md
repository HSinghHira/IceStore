---
site: https://redash.io
source: https://github.com/getredash/redash
screenshots: [Dashboard, Query editor, Chart]
keywords: [business intelligence, sql, dashboards, charts, data visualization, analytics, Metabase, Looker, Tableau]
services:
  - { name: Web app, path: /, icon: table }
variables:
  - name: REDASH_HOST
    group: Server
    default: ""
    description: >-
      The address you open Redash at, like http://192.168.1.20:7520. Used in
      links in emails and alerts.
  - name: REDASH_WEB_WORKERS
    group: Server
    default: "2"
    description: >-
      Web server processes. More handles more people at once and uses more
      memory.
  - name: REDASH_SECRET_KEY
    group: Server
    default: ""
    description: >-
      Your own key for encrypting data source passwords. Leave it out: one
      is made on the first start. Never change it later.
  - name: REDASH_MAIL_SERVER
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server for invites, password resets and alerts.
  - name: REDASH_MAIL_PORT
    group: Email (SMTP)
    default: "25"
    description: >-
      Mail server port.
  - name: REDASH_MAIL_USE_TLS
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true for STARTTLS.
  - name: REDASH_MAIL_USE_SSL
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true for TLS from the start.
  - name: REDASH_MAIL_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server user name.
  - name: REDASH_MAIL_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server password.
  - name: REDASH_MAIL_DEFAULT_SENDER
    group: Email (SMTP)
    default: ""
    description: >-
      The sender address.
  - name: REDASH_PASSWORD_LOGIN_ENABLED
    group: Sign-in
    default: "true"
    description: >-
      Set to false to allow only Google or SAML sign-in.
  - name: REDASH_GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client id, for Sign in with Google.
  - name: REDASH_GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client secret.
  - name: REDASH_LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      DEBUG, INFO, WARNING or ERROR.
---

# Redash

Redash connects to your databases and APIs, lets you write queries in their own language (SQL, MongoDB, Elasticsearch and dozens more), turns the results into charts and puts them on dashboards you can share. It is a self-hosted alternative to Metabase, Looker or Tableau. PostgreSQL, Redis and the query workers run inside this app.

## Features

- Query editor with schema browser and auto-complete
- Charts, pivot tables, maps and more
- Dashboards you can share or embed
- Scheduled refreshes and alerts
- Dozens of data sources: PostgreSQL, MySQL, BigQuery, MongoDB, Google Sheets and more

## How to use

1. Open Redash from your dashboard.
2. Make your admin account on the setup page.
3. Add a data source, write a query and add a chart to a dashboard.

## Before you install

Nothing has to be set first. The database, Redis and Redash's secrets are made on the first start and kept in `/DATA/AppData/redash/data`; back the whole folder up, because data source passwords are encrypted with `REDASH_SECRET_KEY`. The first start takes about four minutes. Open `http://[ZIMAOS-IP-ADDRESS]:7520` right after installing and make the admin account on the setup page. More settings, like email and Google sign-in, are in the Variables tab and are added in the app settings.
