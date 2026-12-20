---
source: https://github.com/traggo/server
keywords: [time tracking, tags, timesheets, Toggl]
screenshots: [Dashboard, Calendar, Time list]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: TRAGGO_DEFAULT_USER_NAME
    group: Admin
    default: "admin"
    description: >-
      Name of the first admin, made on the first start only.
  - name: TRAGGO_DEFAULT_USER_PASS
    group: Admin
    default: ""
    description: >-
      Password of the first admin. Empty makes one for you
      (shown in the logs). Only used on the first start.
  - name: TRAGGO_PASS_STRENGTH
    group: Security
    default: "10"
    description: >-
      bcrypt cost for passwords.
  - name: TRAGGO_LOG_LEVEL
    group: Advanced
    default: "info"
    description: >-
      Log level: debug, info, warn, error.
---

# Traggo

Traggo is a time tracker built on tags instead of fixed projects. Start a timer, add tags like project:website or type:review, and Traggo adds up your time any way you slice it. Build dashboards with pie, bar and line charts and tables, see your days in a list or a calendar, and share the server with other users.

## Features

- Time tracking with free-form tags (key:value)
- List and calendar views
- Dashboards with pie, bar, line charts and tables
- Several users, with an admin
- Light and dark themes
- One small program with SQLite

## How to use

1. Open the app's logs and copy the admin password from the box marked CREDENTIALS.
2. Sign in as admin.
3. Make your tags and start a timer.

## Before you install

The admin password is made on the first start and shown in the CREDENTIALS box in the logs (not admin/admin).
