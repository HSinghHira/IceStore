---
site: https://saltcorn.com
source: https://github.com/saltcorn/saltcorn
screenshots: [Entities, Relationship diagram, Page builder]
keywords: [no code, low code, database apps, app builder, forms, Budibase, Appsmith, Airtable]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SALTCORN_SESSION_SECRET
    group: Secrets
    default: ""
    description: >-
      Made on the first start.
  - name: SALTCORN_NWORKERS
    group: Performance
    default: ""
    description: >-
      Web workers. Leave empty for one per CPU.
---

# Saltcorn

Saltcorn lets you build database web applications without code. Define tables, then make views to list, show and edit their rows, put them on pages and add actions, triggers and plugins. Everything is built in the browser. PostgreSQL runs inside the app.

## Features

- Tables with relations, files and calculated fields
- Views for lists, forms, cards, calendars and charts
- Pages, menus and themes
- Triggers, actions and scheduled jobs
- Plugin store and user roles

## How to use

1. Open Saltcorn from the your dashboard.
2. Create the first account. It becomes the admin.
3. Create a table, then a view for it, and add the view to a page.

## Before you install

The first account you create in the browser is the admin, so do it right after the install. The database, uploaded files and Saltcorn's session secret are kept in the app's data folder.
