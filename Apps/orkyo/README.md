---
site: https://orkyo.com
source: https://github.com/Kymr10n/orkyo-community
screenshots: [Calendar scheduling, Stations and floor plan, Insights, Conflict detection]
keywords: [production scheduling, manufacturing, planning, resources, capacity, shop floor, gantt, conflicts]
services:
  - { name: Orkyo, path: /, icon: globe }
  - { name: Keycloak admin, path: /auth/admin/, icon: server }
variables:
  - name: ORKYO_STARTER_TEMPLATE
    group: General
    default: ""
    description: >-
      Sample setup made once on the first start, on an empty database:
      manufacturing or office. Empty starts with an empty workspace.
  - name: COMMUNITY__TENANTNAME
    group: General
    default: Orkyo Community
    description: >-
      The name of your organisation in Orkyo.
  - name: ORKYO_TRANSFER_MAX_ARCHIVE_BYTES
    group: General
    default: "94371840"
    description: >-
      Largest Data Transfer import archive, in bytes (90 MB).
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for invitations and notices. Empty writes every email,
      invitation links too, to the app log instead.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: SMTP_USE_SSL
    group: Email
    default: "false"
    description: >-
      true for SSL/TLS to the mail server.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server login.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_FROM_EMAIL
    group: Email
    default: ""
    description: >-
      Sender address of Orkyo's emails.
  - name: SMTP_FROM_NAME
    group: Email
    default: Orkyo Community
    description: >-
      Sender name of Orkyo's emails.
  - name: BFF_COOKIE_SECURE
    group: Advanced
    default: ""
    description: >-
      true sends the session cookie only over https. Empty picks it from
      PUBLIC_URL (true for https, false for http).
  - name: BFF_COOKIE_DOMAIN
    group: Advanced
    default: ""
    description: >-
      Cookie domain. Empty ties the cookie to the exact host.
  - name: BFF_ALLOWED_HOSTS
    group: Advanced
    default: ""
    description: >-
      Hosts allowed for sign-in redirects. Empty uses the host of PUBLIC_URL.
  - name: CORS_ALLOWED_ORIGINS
    group: Advanced
    default: ""
    description: >-
      Allowed browser origins for the API. Empty uses PUBLIC_URL.
  - name: METRICS_TOKEN
    group: Advanced
    default: ""
    description: >-
      Token for Prometheus scraping of the API's /metrics. Empty keeps
      metrics off.
---

# Orkyo

Orkyo Community Edition is self-hosted production scheduling. It puts requests, assignments, conflicts and utilisation for your machines, workstations, people and tools in one visual plan, instead of spreadsheets, email and meetings. This is the single-tenant build: one organisation, one database. API, worker, Keycloak sign-in, PostgreSQL and Redis all run inside this one container.

## Features

- Visual planning with a drag-and-drop floor plan editor
- People and equipment scheduling with capability matching and absences
- Conflict detection for double bookings and overloads
- Several sites, utilisation tracking and insights
- Request workflow: teams ask, Orkyo matches resources
- iCal calendar feeds and QR codes on resources
- Works on phone, tablet and desktop
- Optional AI assistant with your own Anthropic API key

## How to use

1. Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7670` with your ZimaOS IP before you install.
2. Wait about 5 minutes on the first start, then open Orkyo.
3. Sign in as `admin@example.com` with `ChangeMe-Admin-1` and pick a new password (12+ characters, upper case, digit, special character).
4. Invite your team from Settings, Users. Orkyo is invitation only.

## Before you install

**PUBLIC_URL is required.** Replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP address. Sign-in runs on Keycloak under `/auth`, and its addresses are built from `PUBLIC_URL`; until it is set, other devices see a short note instead of Orkyo. Behind a reverse proxy with your domain, set `PUBLIC_URL=https://orkyo.example.com`. The first start takes about 5 minutes. The CREDENTIALS box in the app log lists the first login and the Keycloak admin password (Keycloak admin console at `/auth/admin/`). Without `SMTP_HOST`, emails and invitation links are written to the app log. Back up the whole data folder: `state/secrets.env` holds the key that encrypts your data. Upstream publishes amd64 images only. Passkeys and the QR scanner need https.
