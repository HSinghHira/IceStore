---
site: https://twenty.com
source: https://github.com/twentyhq/twenty
keywords: [crm, contacts, sales pipeline, customer relationship, workflows, Salesforce, HubSpot, Pipedrive]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: EMAIL_DRIVER
    group: Email
    default: ""
    description: >-
      smtp to send emails.
  - name: EMAIL_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server.
  - name: EMAIL_SMTP_PORT
    group: Email
    default: ""
    description: >-
      Port of the mail server.
  - name: EMAIL_SMTP_USER
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: EMAIL_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: EMAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Sender of Twenty's emails.
  - name: ENCRYPTION_KEY
    group: Secrets
    default: ""
    description: >-
      Made on the first start. Keep it with your backups.
---

# Twenty

Twenty is an open source CRM that feels like a modern app. Keep people, companies and opportunities in views you can filter, group and arrange as tables or boards, add your own objects and fields, and automate with workflows. PostgreSQL and Redis run inside the app.

## Features

- People, companies and opportunities out of the box
- Custom objects and fields
- Table and Kanban views with filters
- Workflows, notes and tasks
- Email and calendar sync, REST and GraphQL APIs

## How to use

1. Open Twenty from the your dashboard.
2. Sign up. The first account creates your workspace.
3. Import or add your companies and people.

## Before you install

`SERVER_URL` must be the address you open Twenty at, like `http://192.168.1.20:7749`. The first account creates your workspace. The database, Redis, uploaded files and the encryption key are kept in the app's data folder; keep the key with your backups.
