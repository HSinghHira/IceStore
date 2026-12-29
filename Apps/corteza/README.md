---
site: https://cortezaproject.org
source: https://github.com/cortezaproject/corteza
screenshots: [Home, Charts, Calendar]
keywords: [low code, no code, crm, business apps, workflow, records, Salesforce, Airtable, Budibase]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server, with its port, like smtp.example.com:587.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: SMTP_PASS
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      Sender of Corteza's emails.
  - name: LOG_LEVEL
    group: Logs
    default: "warn"
    description: >-
      debug, info, warn or error.
---

# Corteza

Corteza is a low-code platform for building record-based business apps. Design data modules, pages and charts in the browser, automate them with visual workflows, and give people roles and permissions. A ready CRM and case management app can be imported to start from.

## Features

- Build apps from modules, record lists, forms and charts
- Visual workflow editor with triggers and schedules
- Roles, permissions and single sign-on
- REST API for every app you build
- Federation to share records between Corteza servers

## How to use

1. Open Corteza from the your dashboard.
2. Sign up. The first account becomes the administrator.
3. Open Low Code to create a namespace and your first module, or import a ready app.

## Before you install

`DOMAIN` must be the address you open Corteza at, your ZimaOS IP and `:7738` or a domain, or the pages will not load. The first account you sign up gets the administrator role, so sign up right after the install. Data is kept in a SQLite file in the app's data folder.
