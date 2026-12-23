---
site: https://glitchtip.com
source: https://github.com/burke-software/GlitchTip
screenshots: [Issues, Uptime monitors, Issue detail]
keywords: [error tracking, Sentry, crash reporting, uptime monitoring, logs, APM, developer, alerts]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: EMAIL_URL
    group: Email
    default: ""
    description: >-
      Mail server, like smtp://user:password@mail.example.com:587.
      Needed for alerts and password resets.
  - name: DEFAULT_FROM_EMAIL
    group: Email
    default: "webmaster@localhost"
    description: >-
      The From address for emails.
  - name: ENABLE_USER_REGISTRATION
    group: Accounts
    default: "true"
    description: >-
      false stops new sign-ups.
  - name: ENABLE_ORGANIZATION_CREATION
    group: Accounts
    default: ""
    description: >-
      false lets only admins create organizations.
  - name: GLITCHTIP_RETENTION_DAYS
    group: Data
    default: "90"
    description: >-
      How many days to keep events.
  - name: GLITCHTIP_ENABLE_UPTIME
    group: Features
    default: "true"
    description: >-
      Turn uptime monitors on or off.
  - name: GLITCHTIP_UPTIME_ALLOW_PRIVATE_IPS
    group: Features
    default: "false"
    description: >-
      true lets uptime monitors check addresses on your home network.
  - name: GLITCHTIP_ENABLE_LOGS
    group: Features
    default: "true"
    description: >-
      Turn log collection on or off.
  - name: GLITCHTIP_ENABLE_MCP
    group: Features
    default: "false"
    description: >-
      Turn on the MCP server for AI assistants.
  - name: GRANIAN_WORKERS
    group: Performance
    default: "1"
    description: >-
      How many web workers to run.
  - name: VALKEY_URL
    group: Performance
    default: ""
    description: >-
      A Valkey or Redis address for bigger installs. Empty uses
      PostgreSQL.
  - name: SECRET_KEY
    group: Security
    default: ""
    description: >-
      Made for you when empty.
---

# GlitchTip

GlitchTip collects the errors and crashes from your apps, groups them into issues and tells you about them by email or webhook. It works with the Sentry SDKs, so most apps only need a new DSN. It also watches your websites with uptime monitors, collects logs and performance traces, and handles releases and source maps.

## Features

- Error tracking that works with the Sentry SDKs
- Uptime monitors with alerts
- Logs and performance monitoring
- Releases, source maps and debug files
- Organizations, teams and projects

## How to use

1. Open the app logs and find the box marked CREDENTIALS.
2. Sign in at http://[ZIMAOS-IP-ADDRESS]:7937 and create your organization and a project.
3. Copy the project's DSN into your app's Sentry SDK setup.

## Before you install

Set `GLITCHTIP_DOMAIN` to `http://[ZIMAOS-IP-ADDRESS]:7937` with your ZimaOS IP (or your domain) before you start; sign-in and the DSN addresses your apps use are built from it. PostgreSQL runs inside the app and also serves as the cache and task queue, so no Redis is needed. The admin account (`ADMIN_EMAIL`) is made on the first start with a password shown in the app logs, in the box marked CREDENTIALS. To get alert emails, set `EMAIL_URL`.
