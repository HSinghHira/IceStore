---
site: https://www.appsmith.com/
source: https://github.com/appsmithorg/appsmith
keywords: [low-code, internal tools, admin panel, dashboard, app builder, Retool]
screenshots: [Table bound to a query, JavaScript in the editor]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APPSMITH_SIGNUP_DISABLED
    group: Users
    default: "false"
    description: >-
      Set true so only invited people can sign up.
  - name: APPSMITH_DISABLE_TELEMETRY
    group: General
    default: "false"
    description: >-
      Set true to stop sending anonymous usage data.
  - name: APPSMITH_MAIL_ENABLED
    group: Email
    default: "false"
    description: >-
      Set true to send emails (invites, password resets).
  - name: APPSMITH_MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: APPSMITH_MAIL_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: APPSMITH_MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: APPSMITH_MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: APPSMITH_MAIL_FROM
    group: Email
    default: ""
    description: >-
      Who the emails come from.
  - name: APPSMITH_OAUTH2_GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google sign-in client ID.
  - name: APPSMITH_OAUTH2_GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google sign-in client secret.
  - name: APPSMITH_OAUTH2_GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      GitHub sign-in client ID.
  - name: APPSMITH_OAUTH2_GITHUB_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub sign-in client secret.
---

# Appsmith

Appsmith is a low-code builder for internal tools. Drag tables, forms, charts and buttons onto a page, connect them to your databases and APIs (PostgreSQL, MySQL, MongoDB, REST, GraphQL and many more), and add logic with JavaScript. Everything it needs (MongoDB, Redis) is inside the image.

## Features

- Drag-and-drop editor with 45+ widgets
- Connect to 25+ databases and any REST or GraphQL API
- Write JavaScript anywhere for queries and logic
- Git version control, themes and reusable modules
- Users, workspaces and roles

## How to use

1. Open Appsmith right away and make the first account. It becomes the admin.
2. Make a new app and add a datasource, like your database.
3. Drag a table onto the page and bind it to a query.

## Before you install

The first account made becomes the admin, so make yours right after installing.

Appsmith is large (MongoDB, Redis and Java inside) and needs about 2 GB of memory; the first start takes a few minutes.

Appsmith makes its own encryption keys on the first start and keeps them in /DATA/AppData/appsmith/stacks; back up that folder.
