---
source: https://github.com/rustrak/rustrak
screenshots: [Issues]
keywords: [error tracking, crash reporting, exceptions, Sentry]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SSL_PROXY
    group: Web
    default: "false"
    description: >-
      Set to true when a reverse proxy serves the app over
      https, so sign-in cookies are marked secure.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for alerts and invites.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      From address for emails.
  - name: SMTP_TLS
    group: Email
    default: ""
    description: >-
      Mail server encryption, like starttls or tls.
  - name: OIDC_ISSUER_URL
    group: Sign-in
    default: ""
    description: >-
      Address of your OIDC sign-in provider. Turns on single
      sign-on.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Client ID from your sign-in provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Client secret from your sign-in provider.
  - name: OIDC_REDIRECT_URL
    group: Sign-in
    default: ""
    description: >-
      Return address for your sign-in provider.
  - name: OIDC_PROVIDER_NAME
    group: Sign-in
    default: "SSO"
    description: >-
      Name on the sign-in button.
  - name: OIDC_AUTO_PROVISION
    group: Sign-in
    default: "false"
    description: >-
      Make accounts for new people who sign in with the
      provider.
  - name: MAX_EVENTS_PER_MINUTE
    group: Limits
    default: ""
    description: >-
      Most events taken per minute for the whole server.
  - name: MAX_EVENTS_PER_HOUR
    group: Limits
    default: ""
    description: >-
      Most events taken per hour for the whole server.
  - name: RUSTRAK_TELEMETRY
    group: Privacy
    default: "on"
    description: >-
      Set to off to stop anonymous usage numbers.
  - name: RUSTRAK_METRICS
    group: Advanced
    default: "off"
    description: >-
      Turn on the /metrics page. It has no sign-in.
  - name: SESSION_SECRET_KEY
    group: Advanced
    default: "(made for you)"
    description: >-
      Key for sign-in cookies, at least 64 characters. Blank
      means one is made and kept.
  - name: CREATE_SUPERUSER
    group: Advanced
    default: "(made for you)"
    description: >-
      First admin as email:password. Blank means ADMIN_EMAIL
      and a made password.
---

# Rustrak

Rustrak is a self-hosted error tracker that also takes logs, transactions, release health and AI-agent traces. It speaks the Sentry protocol, so the Sentry SDK your apps already use points at Rustrak by changing one string. It runs as one small program with SQLite, so the whole install is one container.

## Features

- Works with the Sentry SDKs you already use
- Errors grouped into issues with stack traces
- Logs, transactions and release health
- Source maps for readable JavaScript errors
- Email alerts and team members
- Single sign-on with OIDC

## How to use

1. Open the app and sign in with the admin email and password from the app log.
2. Make a project and copy its DSN.
3. Put the DSN in your app's Sentry SDK settings.

## Before you install


