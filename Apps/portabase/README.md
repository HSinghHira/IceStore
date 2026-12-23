---
site: https://portabase.io
source: https://github.com/Portabase/portabase
screenshots: [Dashboard, Agents]
keywords: [backup, database backup, restore, PostgreSQL, MySQL, MongoDB, scheduler, agents]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: TELEMETRY
    group: General
    default: "true"
    description: >-
      false stops the anonymous usage counts Portabase sends.
  - name: TRUSTED_DOMAINS
    group: General
    default: ""
    description: >-
      Extra addresses allowed to open Portabase, comma separated, for
      example a domain behind your reverse proxy.
  - name: SKIP_ONBOARDING
    group: General
    default: ""
    description: >-
      true skips the welcome steps after the first account is made.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server. Set SMTP_PORT, SMTP_USER, SMTP_PASSWORD, SMTP_FROM
      and SMTP_SECURE too.
---

# Portabase

Portabase backs up and restores PostgreSQL, MySQL, MariaDB, MongoDB, SQLite, Redis and more. Small agents run next to each database and send the backups to this dashboard, which keeps them on disk or in S3, Google Drive, SFTP, WebDAV and other storage.

## Features

- Backups and restores for PostgreSQL, MySQL, MariaDB, MongoDB, SQLite, Redis, Valkey and more
- Schedules with retention and cleanup
- Agents next to each database, so the dashboard never needs database passwords from far away
- Local storage or S3, Google Drive, Azure, SFTP, WebDAV, FTP, SMB and rclone
- Alerts by email, Slack, Discord, Telegram, ntfy, Gotify and webhooks
- Organizations, projects, roles and two-factor sign-in
- PostgreSQL inside; no other containers

## How to use

1. Set PROJECT_URL to your ZimaOS IP and port 7443, then start Portabase.
2. Open Portabase and create the first account. The first account becomes the admin.
3. Add an agent, run it next to your database, and set a backup schedule.

## Before you install

Set PROJECT_URL to http://[ZIMAOS-IP-ADDRESS]:7443 with your ZimaOS IP before the first start. Until then Portabase only shows a note that says what to set. Then create your account right away: the first account becomes the admin.
