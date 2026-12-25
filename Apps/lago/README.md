---
site: https://getlago.com/
source: https://github.com/getlago/lago
screenshots: [Metrics usage invoices and plans]
keywords: [billing, invoices, usage-based billing, metering, subscriptions, SaaS, Stripe Billing, Chargebee]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: LAGO_DISABLE_SIGNUP
    group: Sign-in
    default: "false"
    description: >-
      Set to true to stop new sign-ups once your account exists.
  - name: LAGO_FROM_EMAIL
    group: Email
    default: ""
    description: >-
      The sender address for invoices and other emails.
  - name: LAGO_SMTP_ADDRESS
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: LAGO_SMTP_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: LAGO_SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: LAGO_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: LAGO_WEBHOOK_ALLOW_PRIVATE_URLS
    group: Webhooks
    default: "false"
    description: >-
      Set to true to send webhooks to addresses on your home network.
  - name: LAGO_USE_AWS_S3
    group: Storage
    default: "false"
    description: >-
      Set to true to keep invoice files in S3 instead of /data.
  - name: LAGO_AWS_S3_ACCESS_KEY_ID
    group: Storage
    default: ""
    description: >-
      Your S3 access key.
  - name: LAGO_AWS_S3_SECRET_ACCESS_KEY
    group: Storage
    default: ""
    description: >-
      Your S3 secret key.
  - name: LAGO_AWS_S3_REGION
    group: Storage
    default: ""
    description: >-
      Your S3 region.
  - name: LAGO_AWS_S3_BUCKET
    group: Storage
    default: ""
    description: >-
      Your S3 bucket.
  - name: LAGO_AWS_S3_ENDPOINT
    group: Storage
    default: ""
    description: >-
      The address of an S3-compatible server
  - name: GOOGLE_AUTH_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google client ID
  - name: GOOGLE_AUTH_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google client secret.
---

# Lago

Lago is an open source billing platform for usage-based pricing. Send usage events from your product, define billable metrics and plans, and Lago works out what each customer owes, makes invoices and credit notes, and tracks wallets and coupons. PostgreSQL and Redis run inside this one app.

## Features

- Billable metrics from usage events
- Plans with subscription, usage and graduated prices
- Invoices, credit notes, coupons and prepaid wallets
- Billing API and webhooks for your product
- Payments through Stripe, Adyen or GoCardless

## How to use

1. Open the app and sign up. Your account owns the first organization.
2. Make a billable metric and a plan.
3. Add a customer and subscribe them to the plan.
4. Send usage events to http://[ZIMAOS-IP-ADDRESS]:7826/api/v1/events with the API key from Developers.

## Before you install

Invoice PDFs are turned off in this app, because upstream's PDF service is a large Chrome-based image. Invoices still work and can be seen in the app and through the API.
