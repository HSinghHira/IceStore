---
site: https://www.tooljet.com/
source: https://github.com/ToolJet/ToolJet
keywords: [low-code, internal tools, admin panel, dashboards, app builder, Retool, Appsmith]
screenshots: [App builder, Data sources, Apps dashboard]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DISABLE_SIGNUPS
    group: Accounts
    default: ""
    description: >-
      Set to true so only invited people can join.
  - name: USER_SESSION_EXPIRY
    group: Accounts
    default: "2880"
    description: >-
      Minutes before people must sign in again.
  - name: DEFAULT_FROM_EMAIL
    group: Email
    default: ""
    description: >-
      The sender address for ToolJet emails.
  - name: SMTP_DOMAIN
    group: Email
    default: ""
    description: >-
      Your mail server
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      The mail server port.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: SSO_GOOGLE_OAUTH2_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google client ID
  - name: SSO_GIT_OAUTH2_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      GitHub client ID
  - name: SSO_GIT_OAUTH2_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub client secret.
  - name: SSO_ACCEPTED_DOMAINS
    group: Sign-in
    default: ""
    description: >-
      Only allow these email domains, comma separated.
  - name: ENABLE_MULTIPLAYER_EDITING
    group: Editor
    default: "true"
    description: >-
      Set to false to turn off editing together in real time.
  - name: CHECK_FOR_UPDATES
    group: Server
    default: "true"
    description: >-
      Set to false to stop checking for new ToolJet versions.
---

# ToolJet

ToolJet is an open source low-code platform. Drag and drop tables, forms, charts and buttons, connect them to your databases and APIs (PostgreSQL, MySQL, MongoDB, REST, Google Sheets and many more), and share the finished app with your team. It also has its own built-in database. PostgreSQL and PostgREST run inside this one app.

## Features

- Drag-and-drop app builder with 45+ components
- Connect to 75+ databases, APIs and services
- ToolJet Database, a built-in table store
- Workflows and JavaScript or Python queries
- Users, groups and permissions

## How to use

1. Open the app and make your admin account.
2. Add a data source, like a database or an API.
3. Build an app with drag and drop, then release it to your team.

## Before you install

Set PUBLIC_URL to http://[ZIMAOS-IP-ADDRESS]:7819 with your ZimaOS IP before you install: ToolJet sends every browser to that address. ToolJet's image is for Intel and AMD processors only. The first start takes a few minutes while the databases are set up.
