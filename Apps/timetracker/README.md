---
site: https://github.com/DRYTRIX/TimeTracker
source: https://github.com/DRYTRIX/TimeTracker
screenshots: [Reports, Projects]
keywords: [time tracking, timesheets, invoices, projects, freelance, billing, Toggl, Harvest, Clockify]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CURRENCY
    group: General
    default: "EUR"
    description: >-
      The currency for rates and invoices.
  - name: ALLOW_SELF_REGISTER
    group: Accounts
    default: ""
    description: >-
      true lets anyone create an account from the sign-in page. You can
      also set it in the setup.
  - name: ADMIN_USERNAMES
    group: Accounts
    default: "admin"
    description: >-
      User names that become admins, comma separated.
  - name: ROUNDING_MINUTES
    group: Time
    default: "1"
    description: >-
      Rounds tracked time to this many minutes.
  - name: SINGLE_ACTIVE_TIMER
    group: Time
    default: "true"
    description: >-
      false lets one user run several timers at once.
  - name: IDLE_TIMEOUT_MINUTES
    group: Time
    default: "30"
    description: >-
      Minutes without activity before a timer counts as idle.
  - name: MAIL_SERVER
    group: Email
    default: ""
    description: >-
      Your mail server. Set MAIL_PORT, MAIL_USE_TLS, MAIL_USERNAME,
      MAIL_PASSWORD and MAIL_DEFAULT_SENDER too.
  - name: AUTH_METHOD
    group: Sign-in
    default: ""
    description: >-
      oidc or both turns on OIDC sign-in. Set OIDC_ISSUER, OIDC_CLIENT_ID
      and OIDC_CLIENT_SECRET too.
---

# TimeTracker

TimeTracker tracks your working time with timers or manual entries, organizes it by client, project and task, and turns it into reports and invoices. It also has a Kanban board, expenses and a light CRM.

## Features

- Start and stop timers, or log time by hand
- Clients, projects, tasks and a Kanban board
- Reports with billable and non-billable hours
- Invoices, payments and expenses
- Idle detection and time rounding
- Several users with roles; OIDC sign-in
- Focus mode that hides what you do not need
- PostgreSQL inside; no other containers

## How to use

1. Open TimeTracker and follow the 7-step setup.
2. On the sign-in page, type admin and your own password. That makes the admin account.
3. Add a client and a project, then start your first timer.

## Before you install

Open TimeTracker right after installing and finish its setup. Then sign in as admin with a password you choose: the first sign-in makes the admin account, so do it before anyone else opens the page.
