---
site: https://automatisch.io
source: https://github.com/automatisch/automatisch
screenshots: [Flow editor, Connected apps]
keywords: [automation, workflow, integrations, webhooks, no-code, Zapier, n8n, Make]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN_EMAIL
    group: First start
    default: "admin@example.com"
    description: >-
      The email of the first admin. Only used on the very first start.
  - name: ADMIN_PASSWORD
    group: First start
    default: ""
    description: >-
      The first admin password. Empty: one is made and shown in the log.
  - name: WEBHOOK_URL
    group: Web
    default: ""
    description: >-
      A different public address for webhooks, like a tunnel to your
      server.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, for invites and password resets.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: SMTP_SECURE
    group: Email
    default: "false"
    description: >-
      true for a TLS connection from the start.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      The mail server user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      The mail server password.
  - name: FROM_EMAIL
    group: Email
    default: ""
    description: >-
      The address emails come from.
  - name: TELEMETRY_ENABLED
    group: Privacy
    default: "false"
    description: >-
      true sends anonymous usage data to Automatisch.
  - name: ENABLE_BULLMQ_DASHBOARD
    group: Queue
    default: "false"
    description: >-
      true turns on the job queue dashboard at /admin/queues.
  - name: BULLMQ_DASHBOARD_USERNAME
    group: Queue
    default: ""
    description: >-
      The queue dashboard user name.
  - name: BULLMQ_DASHBOARD_PASSWORD
    group: Queue
    default: ""
    description: >-
      The queue dashboard password.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug for more detail in the log.
---

# Automatisch

Automatisch is an open source alternative to Zapier. Build flows that start on a trigger, like a new email, form answer or webhook, and then act in other apps: post a message, add a row, send an email. Your data stays on your own server.

## Features

- Flows with a trigger and many actions
- Connections to apps like GitHub, Slack, Google Sheets and Discord
- Webhooks, schedules and HTTP requests
- A run history for every flow
- Users and roles
- Import and export flows

## How to use

1. Open the Automatisch log in the ZimaOS app settings and copy the admin email and password.
2. Open Automatisch and sign in.
3. Click Create flow, pick a trigger app and add your actions.

## Before you install

Replace `[ZIMAOS-IP-ADDRESS]` in `APP_URL` with your ZimaOS IP address; webhook links use it. Automatisch, PostgreSQL, Redis and the worker run in one container. Upstream seeds the admin user@automatisch.io with the password sample; this build makes a password for each install and shows it in the log.
