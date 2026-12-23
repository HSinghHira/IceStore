---
site: https://kalende.fr
source: https://github.com/cunae-dev/kalende
screenshots: [Month view, Month view in the dark theme]
keywords: [subscriptions, recurring expenses, bills, budget, finance, household, Bobby, Wallos]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: KALENDE_MODE
    group: General
    default: "standalone"
    description: >-
      standalone (one space) or multi (several spaces). Read once, on
      the first start.
  - name: KALENDE_SIGNUP
    group: General
    default: "closed"
    description: >-
      multi only: open lets anyone sign up (needs email).
  - name: KALENDE_PUBLIC_URL
    group: General
    default: ""
    description: >-
      The address people use to open Kalende, such as
      http://[ZIMAOS-IP-ADDRESS]:7952. Needed for email.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server. Leave empty for no email.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: SMTP_SECURE
    group: Email
    default: "starttls"
    description: >-
      tls or starttls.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail password.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      Sender address.
  - name: KALENDE_WEBHOOK_ALLOW_PRIVATE
    group: General
    default: "off"
    description: >-
      on allows webhooks to addresses on your network (standalone only,
      HTTPS needed).
  - name: TRUST_PROXY
    group: General
    default: ""
    description: >-
      Address or network of an HTTPS reverse proxy in front of Kalende.
  - name: CORS_ORIGINS
    group: General
    default: ""
    description: >-
      For the mobile app: https://localhost,capacitor://localhost
  - name: KALENDE_RATES_URL
    group: General
    default: ""
    description: >-
      Exchange rates source. Empty uses the public Frankfurter service;
      off turns it off.
  - name: KALENDE_ICON_LIBRARY
    group: General
    default: ""
    description: >-
      Icon library. Empty uses dashboard-icons on GitHub; off turns it
      off.
  - name: KALENDE_ICON_MAX_BYTES
    group: General
    default: ""
    description: >-
      Largest subscription icon, in bytes (default 1 MB).
  - name: LOG_LEVEL
    group: General
    default: "info"
    description: >-
      Log detail.
---

# Kalende

Kalende keeps track of your subscriptions and recurring costs. You enter each one once, and Kalende works out every due date, what the month and the year cost, and what is left after the recurring bills. It never connects to your bank. Several people can share one space, and there is an Android app. PostgreSQL is built in, so it runs as one container.

## Features

- Subscriptions and recurring income every N weeks, months or years
- Price changes over time and end dates
- Month view with a spending limit, calendar of due dates and what is left
- Year overview and charts
- Shared spaces for a household, with roles
- 200+ service logos
- Email reminders and webhooks
- No bank connection, ever
- PostgreSQL built in

## How to use

1. Open Kalende and type the setup code from the app log.
2. Make your admin account and name your space.
3. Add your subscriptions and recurring income.

## Before you install

Type the **setup code from the CREDENTIALS box in the app log** on the first visit (made on the first start; set `KALENDE_SETUP_CODE` to pick your own), then make your admin account. PostgreSQL runs inside the container. Kalende works over plain http on your network; the Android app wants HTTPS through a reverse proxy ([guide](https://doc.kalende.fr/en/installation)).
