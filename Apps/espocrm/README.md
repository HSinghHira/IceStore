---
site: https://www.espocrm.com/
source: https://github.com/espocrm/espocrm
keywords: [crm, sales, customers, contacts, leads, marketing, Salesforce, HubSpot]
screenshots: [Leads]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ESPOCRM_ADMIN_USERNAME
    group: First install
    default: "admin"
    description: >-
      The admin's user name.
  - name: ESPOCRM_ADMIN_PASSWORD
    group: First install
    default: ""
    description: >-
      The admin's password. Empty makes one for you (shown in the
      logs).
  - name: ESPOCRM_LANGUAGE
    group: First install
    default: "en_US"
    description: >-
      Default language, like de_DE.
  - name: ESPOCRM_TIME_ZONE
    group: First install
    default: "UTC"
    description: >-
      Default time zone, like Europe/Berlin.
  - name: ESPOCRM_DEFAULT_CURRENCY
    group: First install
    default: "USD"
    description: >-
      Default currency.
  - name: ESPOCRM_DATE_FORMAT
    group: First install
    default: ""
    description: >-
      Date format, like DD.MM.YYYY.
  - name: ESPOCRM_TIME_FORMAT
    group: First install
    default: ""
    description: >-
      Time format, like HH:mm.
  - name: ESPOCRM_WEEK_START
    group: First install
    default: ""
    description: >-
      0 for Sunday, 1 for Monday.
---

# EspoCRM

EspoCRM is a customer relationship manager. Keep accounts, contacts, leads and deals in one place, track emails, calls, meetings and tasks, run support cases and email campaigns, and build your own fields and entities. This app installs EspoCRM on the first start, with MariaDB built in.

## Features

- Accounts, contacts, leads, opportunities and cases
- Email sync, calendar, calls, meetings and tasks
- Campaigns, mass email and web-to-lead forms
- Entity manager and layout editor to fit your business
- Reports, workflows and a REST API

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in ESPOCRM_SITE_URL with your ZimaOS IP.
2. Open the app's logs and find the box marked CREDENTIALS.
3. Sign in with that user name and password.

## Before you install

Set ESPOCRM_SITE_URL to the address you open EspoCRM at before you install; it only works at that address.

EspoCRM installs itself on the first start; the admin login is in the app's logs (the box marked CREDENTIALS).

Scheduled jobs (email fetching, reminders) run inside the same container, so there is no extra daemon to install.
