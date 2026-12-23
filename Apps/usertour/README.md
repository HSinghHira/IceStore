---
site: https://www.usertour.io
source: https://github.com/usertour/usertour
screenshots: [Flows]
keywords: [onboarding, product tours, checklists, surveys, user engagement, Appcues, Userpilot, Pendo]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: EMAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, for invites and password resets.
  - name: EMAIL_PORT
    group: Email
    default: ""
    description: >-
      The mail server port.
  - name: EMAIL_USER
    group: Email
    default: ""
    description: >-
      The mail server user name.
  - name: EMAIL_PASS
    group: Email
    default: ""
    description: >-
      The mail server password.
  - name: EMAIL_SENDER
    group: Email
    default: ""
    description: >-
      The sender, like YourApp <you@example.com>.
  - name: APP_HOMEPAGE_URL
    group: Web
    default: ""
    description: >-
      The public address of Usertour.
  - name: GITHUB_AUTH_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      true turns on GitHub sign-in. Set GITHUB_CLIENT_ID,
      GITHUB_CLIENT_SECRET and GITHUB_CALLBACK_URL too.
  - name: GOOGLE_AUTH_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      true turns on Google sign-in. Set GOOGLE_CLIENT_ID,
      GOOGLE_CLIENT_SECRET and GOOGLE_CALLBACK_URL too.
  - name: JWT_EXPIRATION_TIME
    group: Security
    default: "1h"
    description: >-
      How long a sign-in token lasts.
  - name: JWT_REFRESH_EXPIRATION_TIME
    group: Security
    default: "7d"
    description: >-
      How long you stay signed in.
---

# Usertour

Usertour is an open source alternative to Appcues and Userpilot. Build product tours, onboarding checklists, launchers, banners and surveys in a visual builder, then show them in your own web app with the Usertour.js snippet.

## Features

- Product tours with tooltips and modals
- Onboarding checklists
- Launchers, banners and resource centers
- In-app surveys and NPS
- Targeting by user attributes and events
- Analytics for every flow

## How to use

1. Open Usertour and make the first System Admin account.
2. Make a flow in the visual builder.
3. Add the Usertour.js snippet to your web app to show it.

## Before you install

Make the first System Admin account right after the install. Usertour, PostgreSQL and Redis run in one container; the database password and sign-in secret are made for each install.
