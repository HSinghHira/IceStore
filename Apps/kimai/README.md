---
site: https://www.kimai.org/
source: https://github.com/kimai/kimai
keywords: [time tracking, timesheets, invoices, freelancers, billing, Toggl, Harvest]
screenshots: [Dashboard, Project report]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMINPASS
    group: First start
    default: ""
    description: >-
      The admin's password. Empty makes one for you (shown in the
      logs).
  - name: TRUSTED_PROXIES
    group: Network
    default: ""
    description: >-
      Your reverse proxy's address, like 172.17.0.0/16.
  - name: MAILER_URL
    group: Email
    default: ""
    description: >-
      Your mail server, like smtp://user:pass@smtp.example.com:587.
  - name: MAILER_FROM
    group: Email
    default: ""
    description: >-
      Who the emails come from.
  - name: TIMEZONE
    group: General
    default: ""
    description: >-
      Default time zone for new users, like Europe/Berlin.
---

# Kimai

Kimai is a time-tracking app. Start and stop timers or enter hours, sort them by customer, project and activity, and turn them into reports and invoices. It works for one freelancer or a company with many teams. MariaDB is built in, so it is one container with nothing else to set up.

## Features

- Timers and timesheets on any device
- Customers, projects, activities and budgets
- Invoices from your timesheets, with templates
- Reports and exports (PDF, Excel, CSV)
- Teams, roles, approvals and many languages

## How to use

1. Open the app's logs and find the box marked CREDENTIALS.
2. Sign in to Kimai with that user name and password.
3. Add a customer, a project and an activity, then start a timer.

## Before you install

Kimai makes its admin (user name admin) on the first start; the password is in the app's logs (the box marked CREDENTIALS).

Kimai makes its own app secret and keeps it in /DATA/AppData/kimai/data; back up that folder with the database folder.
