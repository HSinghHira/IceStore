---
site: https://eigenfocus.com
source: https://github.com/Eigenfocus/eigenfocus
keywords: [project management, kanban, issues, time tracking, tasks, Trello, Jira]
screenshots: [Issue list]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DEFAULT_HOST_URL
    group: Address
    default: ""
    description: >-
      The address you open Eigenfocus at, like
      http://[ZIMAOS-IP-ADDRESS]:7014. Only used for links in emails.
  - name: HTTP_AUTH_USER
    group: Sign-in
    default: ""
    description: >-
      User name for a simple browser password prompt. Set it with
      HTTP_AUTH_PASSWORD to lock the app.
  - name: HTTP_AUTH_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Password for that prompt.
  - name: FORCE_SSL
    group: HTTPS
    default: "false"
    description: >-
      Send every visit to https. Only for use behind a reverse proxy with
      a certificate.
  - name: ASSUME_SSL_REVERSE_PROXY
    group: HTTPS
    default: "false"
    description: >-
      Treat every visit as https. Set true with FORCE_SSL when your reverse
      proxy handles https, or the page keeps reloading.
  - name: POSTGRES_HOST
    group: Database
    default: ""
    description: >-
      Use a PostgreSQL server instead of the built-in SQLite file. Leave
      blank for SQLite.
  - name: POSTGRES_PORT
    group: Database
    default: "5432"
    description: >-
      PostgreSQL port.
  - name: POSTGRES_DB_USER
    group: Database
    default: ""
    description: >-
      PostgreSQL user.
  - name: POSTGRES_DB_PASSWORD
    group: Database
    default: ""
    description: >-
      PostgreSQL password.
  - name: POSTGRES_DB_NAME
    group: Database
    default: ""
    description: >-
      PostgreSQL database name, like eigenfocus_production.
---

# Eigenfocus

Eigenfocus is a simple project manager for one person. Plan work on boards and lists, track the time you spend, and use the Focus Space with timers and calm sounds when it's time to get it done. This is the free edition.

## Features

- Unlimited projects, boards and issues
- List and board views
- Markdown descriptions and file attachments
- Labels, comments and due dates
- Time tracking with reports, and a Focus Space with timers

## How to use

1. Open Eigenfocus and make your first project.
2. Add issues to the board and drag them between columns.
3. Start a timer on an issue to track your time.

## Before you install

The free edition has no users or login: anyone on your network who opens http://[ZIMAOS-IP-ADDRESS]:7014 can see and change everything. To lock it, set HTTP_AUTH_USER and HTTP_AUTH_PASSWORD in the app settings and the browser asks for them. The secret key is made on first start and kept in the data folder, next to the SQLite database and your attachments. Multiple users, the API and SSO are in the paid Pro edition, which is not this image.
