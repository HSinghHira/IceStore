---
site: https://seatsurfing.io
source: https://github.com/seatsurfing/seatsurfing
screenshots: [Book a desk on the floor map, Admin dashboard, Areas]
keywords: [desk booking, hot desking, office, meeting rooms, parking, floor plan, workplace]
services:
  - { name: Web App, path: /ui/, icon: globe }
variables:
  - name: INIT_ORG_NAME
    group: First start
    default: "Sample Company"
    description: >-
      The name of your organization. Only used on the very first start.
  - name: INIT_ORG_USER
    group: First start
    default: "admin"
    description: >-
      The first admin user name. Only used on the very first start.
  - name: INIT_ORG_PASS
    group: First start
    default: ""
    description: >-
      The first admin password. Empty: one is made and shown in the log.
  - name: INIT_ORG_LANGUAGE
    group: First start
    default: "en"
    description: >-
      The language of your organization, like de or fr.
  - name: PUBLIC_SCHEME
    group: Web
    default: "http"
    description: >-
      https if you reach Seatsurfing through a reverse proxy with HTTPS.
  - name: PUBLIC_PORT
    group: Web
    default: "7401"
    description: >-
      The port in links Seatsurfing makes. 443 behind an HTTPS proxy.
  - name: SMTP_HOST
    group: Email
    default: "127.0.0.1"
    description: >-
      Your mail server, for invites and password resets.
  - name: SMTP_PORT
    group: Email
    default: "25"
    description: >-
      The mail server port.
  - name: SMTP_START_TLS
    group: Email
    default: "0"
    description: >-
      1 uses STARTTLS.
  - name: SMTP_AUTH
    group: Email
    default: "0"
    description: >-
      1 signs in to the mail server.
  - name: SMTP_AUTH_USER
    group: Email
    default: ""
    description: >-
      The mail server user name.
  - name: SMTP_AUTH_PASS
    group: Email
    default: ""
    description: >-
      The mail server password.
  - name: MAIL_SENDER_ADDRESS
    group: Email
    default: "no-reply@localhost"
    description: >-
      The address emails come from.
  - name: DISABLE_PASSWORD_LOGIN
    group: Security
    default: "0"
    description: >-
      1 allows only passkeys and SSO.
  - name: MAX_SESSIONS_PER_USER
    group: Security
    default: "10"
    description: >-
      How many devices one user can be signed in on.
  - name: DISABLE_ANONYMOUS_USAGE_STATS
    group: Privacy
    default: "0"
    description: >-
      1 stops the anonymous usage numbers.
  - name: DISABLE_VERSION_CHECK
    group: Privacy
    default: "0"
    description: >-
      1 stops the check for new versions.
---

# Seatsurfing

Seatsurfing lets people book desks, meeting rooms and parking spots. Draw your floors and spaces, and your team picks a free place on a map or from a list, on the web or on their phone.

## Features

- Book desks, rooms and parking on floor maps
- See who sits where and who is in today
- Recurring bookings and approval rules
- Groups, roles and limits per area
- Passkeys, SSO with OAuth and OIDC
- Calendar invites by email

## How to use

1. Open the Seatsurfing log in the ZimaOS app settings and copy the admin email and password.
2. Open Seatsurfing and sign in.
3. Go to Admin, add a location with a floor map and place your desks.

## Before you install

Nothing needs to be set. This is an all-in-one build: Seatsurfing and its PostgreSQL run in one container. On first start it makes the admin password and shows it in the log with the email `admin@seatsurfing.local`.
