---
site: https://directus.io/
source: https://github.com/directus/directus
keywords: [headless cms, cms, api, database, content management, Strapi, Contentful]
screenshots: [Products collection with the AI assistant]
services:
  - { name: Studio, path: /admin, icon: monitor }
  - { name: API, path: /items/, icon: code }
variables:
  - name: ADMIN_PASSWORD
    group: First start
    default: ""
    description: >-
      The first admin's password. Empty makes one for you (shown in
      the logs).
  - name: PUBLIC_URL
    group: General
    default: ""
    description: >-
      The address you open Directus at, like
      http://192.168.1.20:7099, for links in emails and files.
  - name: DB_CLIENT
    group: Database
    default: ""
    description: >-
      pg, mysql or sqlite3. Empty uses the built-in SQLite file.
  - name: DB_HOST
    group: Database
    default: ""
    description: >-
      Your database server.
  - name: DB_PORT
    group: Database
    default: ""
    description: >-
      Its port.
  - name: DB_DATABASE
    group: Database
    default: ""
    description: >-
      Database name.
  - name: DB_USER
    group: Database
    default: ""
    description: >-
      Database user.
  - name: DB_PASSWORD
    group: Database
    default: ""
    description: >-
      Database password.
  - name: EMAIL_TRANSPORT
    group: Email
    default: "sendmail"
    description: >-
      smtp to send through your mail server.
  - name: EMAIL_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: EMAIL_SMTP_PORT
    group: Email
    default: ""
    description: >-
      The mail server port.
  - name: EMAIL_SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: EMAIL_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: EMAIL_FROM
    group: Email
    default: ""
    description: >-
      Who the emails come from.
  - name: CORS_ENABLED
    group: API
    default: "false"
    description: >-
      Set true to let websites call the API from a browser.
  - name: CORS_ORIGIN
    group: API
    default: ""
    description: >-
      Which websites, like https://example.com.
  - name: TELEMETRY
    group: General
    default: "true"
    description: >-
      Set false to stop sending anonymous usage data.
---

# Directus

Directus turns a SQL database into a REST and GraphQL API with a friendly no-code studio. Model your content, manage files, set roles and permissions, build dashboards and automate with flows. It uses a built-in SQLite database by default, or your own PostgreSQL or MySQL.

## Features

- Visual data modelling on SQL databases
- Instant REST and GraphQL APIs
- File library with image transformations
- Roles, permissions and multiple languages
- Flows for automation, insights dashboards and extensions

## How to use

1. Open the app's logs and find the box marked CREDENTIALS.
2. Sign in at /admin with that email and password.
3. Make a collection and add items.

## Before you install

Directus makes its admin on the first start; the email and password are in the app's logs (the box marked CREDENTIALS).

By default the data is in a SQLite file in /DATA/AppData/directus/database. To use PostgreSQL or MySQL, set the DB_ settings before the first start.
