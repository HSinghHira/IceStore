---
site: https://krayincrm.com/
source: https://github.com/krayin/laravel-crm
screenshots: [Dashboard]
keywords: [CRM, sales, leads, contacts, pipeline, deals, Salesforce, HubSpot]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: APP_LOCALE
    group: Server
    default: "en"
    description: >-
      The language code
  - name: APP_CURRENCY
    group: Server
    default: "USD"
    description: >-
      The currency code for deals and quotes.
  - name: APP_TIMEZONE
    group: Server
    default: "UTC"
    description: >-
      The time zone the app uses for dates.
---

# Krayin CRM

Krayin is a free and open source CRM built on Laravel. Track leads through a sales pipeline, keep your contacts and organizations, log calls, meetings and emails, send quotes, and build web forms that turn visitors into leads. MySQL runs inside this one app.

## Features

- Leads in a drag-and-drop sales pipeline
- Contacts, organizations and products
- Activities, notes, calls and meetings
- Quotes and email inbox
- Web forms that make new leads
- Roles and permissions for your team

## How to use

1. Open the app log. The CREDENTIALS box shows the admin email and password.
2. Sign in at /admin/login.
3. Add your pipeline stages, then your first lead.

## Before you install

The admin email and password are made on the first start and shown in the CREDENTIALS box in the app log.
