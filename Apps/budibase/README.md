---
site: https://budibase.com/
source: https://github.com/Budibase/budibase
keywords: [low-code, internal tools, forms, workflows, app builder, Retool, Airtable]
screenshots: [Requests app, Agent settings]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: BUDIBASE_ENVIRONMENT
    group: General
    default: "PRODUCTION"
    description: >-
      Keep PRODUCTION.
  - name: DISABLE_TELEMETRY
    group: General
    default: ""
    description: >-
      Set true to stop sending anonymous usage data.
---

# Budibase

Budibase is a low-code platform for internal apps. Build forms, tables, portals and approval apps on top of its built-in database or your own (PostgreSQL, MySQL, REST APIs and more), and automate work with workflows. Everything it needs is inside the single image, and it makes its own secrets on the first start.

## Features

- Drag-and-drop app builder with responsive design
- Built-in database, or connect PostgreSQL, MySQL, MongoDB, REST and more
- Automations triggered by data, schedules or webhooks
- AI agents and AI columns
- Users, groups and roles

## How to use

1. Open Budibase right away and make the admin account.
2. Make an app and add a data source or a built-in table.
3. Generate screens and publish the app.

## Before you install

Budibase makes its own passwords and keys on the first start and keeps them in /DATA/AppData/budibase/data/.env. Back up that folder; without the .env file the data can't be opened.

Make the admin account on your first visit, right after installing.

It runs CouchDB, Redis, MinIO and the app servers inside one container, so it needs about 2 GB of memory.
