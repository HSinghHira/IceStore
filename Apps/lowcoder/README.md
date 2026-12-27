---
site: https://www.lowcoder.cloud/
source: https://github.com/lowcoder-org/lowcoder
keywords: [lowcoder, low-code, internal tools, retool, app builder, dashboards]
variables:
  - name: LOWCODER_EMAIL_SIGNUP_ENABLED
    group: Login
    default: "true"
    description: >-
      Set to false to stop new sign-ups after you made your account.
  - name: LOWCODER_WORKSPACE_MODE
    group: Login
    default: "SAAS"
    description: >-
      SAAS lets each user have workspaces; ENTERPRISE uses one.
  - name: LOWCODER_SUPERUSER_USERNAME
    group: Login
    default: ""
    description: >-
      An admin email made on the first start.
  - name: LOWCODER_SUPERUSER_PASSWORD
    group: Login
    default: ""
    description: >-
      The password for that admin.
---

# Lowcoder

Lowcoder is an open-source low-code platform for internal tools. Drag tables, forms, charts and buttons onto a page, connect them to databases and APIs, and add logic with JavaScript. Share the apps with your team or embed them. This image has everything inside, MongoDB and Redis included.

## Features

- Drag-and-drop app builder
- Databases and REST APIs as data sources
- JavaScript for logic
- Modules and themes
- Users, groups and permissions

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8323.
2. Sign up. The first account is the admin.
3. Make an app and connect a data source.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8323 right after installing and sign up, because the first account is the admin. The first start takes a few minutes.
