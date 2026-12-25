---
site: https://getconvoy.io/
source: https://github.com/frain-dev/convoy
screenshots: [Event deliveries, Getting started]
keywords: [webhooks, webhook gateway, api, events, retries, Svix, Hookdeck]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: CONVOY_SIGNUP_ENABLED
    group: Accounts
    default: "false"
    description: >-
      Set to true to let people make their own accounts.
  - name: CONVOY_LOGGER_LEVEL
    group: Logs
    default: "error"
    description: >-
      How much Convoy writes to the log (debug or info or warn or error).
  - name: CONVOY_SMTP_PROVIDER
    group: Email
    default: ""
    description: >-
      The name of your email provider.
  - name: CONVOY_SMTP_URL
    group: Email
    default: ""
    description: >-
      Your SMTP server address.
  - name: CONVOY_SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Your SMTP server port.
  - name: CONVOY_SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Your SMTP user name.
  - name: CONVOY_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Your SMTP password.
  - name: CONVOY_SMTP_FROM
    group: Email
    default: ""
    description: >-
      The address emails come from.
  - name: CONVOY_SMTP_REPLY_TO
    group: Email
    default: ""
    description: >-
      The reply-to address.
  - name: CONVOY_SMTP_SSL
    group: Email
    default: "false"
    description: >-
      Set to true for SMTP over SSL.
  - name: CONVOY_RETENTION_ENABLED
    group: Data
    default: "true"
    description: >-
      Set to false to keep events forever.
  - name: CONVOY_RETENTION_PERIOD
    group: Data
    default: "720h"
    description: >-
      How long to keep events.
  - name: CONVOY_MAX_RESPONSE_SIZE
    group: Data
    default: "50"
    description: >-
      The largest endpoint response Convoy saves
  - name: CONVOY_API_RATE_LIMIT
    group: Limits
    default: "1000"
    description: >-
      API requests allowed per minute.
  - name: CONVOY_INSTANCE_INGEST_RATE
    group: Limits
    default: "1000"
    description: >-
      Incoming webhooks allowed per second.
  - name: CONVOY_MAX_RETRY_SECONDS
    group: Limits
    default: "0"
    description: >-
      The longest wait between retries
  - name: CONVOY_ENABLE_FEATURE_FLAG
    group: Features
    default: ""
    description: >-
      Feature flags to turn on
  - name: CONVOY_LICENSE_KEY
    group: Features
    default: ""
    description: >-
      A Convoy license key
  - name: CONVOY_GOOGLE_OAUTH_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      Set to true for Google sign-in.
  - name: CONVOY_GOOGLE_OAUTH_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Your Google OAuth client ID.
  - name: CONVOY_GOOGLE_OAUTH_REDIRECT_URL
    group: Sign-in
    default: ""
    description: >-
      Your Google OAuth redirect address.
  - name: CONVOY_PROM_DSN
    group: Monitoring
    default: ""
    description: >-
      A Prometheus address for metrics.
  - name: CONVOY_SENTRY_DSN
    group: Monitoring
    default: ""
    description: >-
      A Sentry DSN for error reports.
---

# Convoy

Convoy is a webhooks gateway. Use it to send webhooks from your own apps to your customers' endpoints, with retries, rate limits, signatures and circuit breakers, or to receive webhooks from services like GitHub and Stripe and pass them on to your apps. Every event and delivery attempt is logged so you can see what happened and send it again. PostgreSQL and Redis run inside this one app.

## Features

- Outgoing webhooks with retries, signatures and rate limits
- Incoming webhooks from GitHub, Stripe, Shopify and other sources
- Event log with every delivery attempt and one-click resend
- Endpoint portal links you can give to your customers
- Subscriptions and filters to route events
- Projects, teams and API keys

## How to use

1. Set PUBLIC_URL to the address other apps reach Convoy on before you install.
2. Open the app and sign in with superuser@default.com and the password from the CREDENTIALS box in the app log.
3. Make a project, add endpoints and send events with the API, or add a source to receive webhooks.

## Before you install

Convoy builds incoming webhook and portal links from PUBLIC_URL, so set it to http://[ZIMAOS-IP-ADDRESS]:7841 with your ZimaOS IP address before you install. Sign in as superuser@default.com; upstream's password for it is "default", and this app gives it a password made for your install instead, shown in the CREDENTIALS box.
