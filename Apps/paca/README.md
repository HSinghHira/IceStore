---
site: https://github.com/Paca-AI/paca
source: https://github.com/Paca-AI/paca
screenshots: [Automation workflow editor]
keywords: [project management, kanban, scrum, sprints, issue tracker, tasks, agile, Jira, Trello, Linear]
services:
  - { name: Paca, path: /, icon: globe }
variables:
  - name: JWT_ACCESS_TTL
    group: Sign-in
    default: "15m"
    description: >-
      How long a sign-in token lasts before it is renewed, like 15m.
  - name: JWT_REFRESH_TTL
    group: Sign-in
    default: "168h"
    description: >-
      How long people stay signed in, like 168h for 7 days.
  - name: JWT_REFRESH_SESSION_TTL
    group: Sign-in
    default: "24h"
    description: >-
      How long a sign-in lasts when "remember me" is not ticked.
  - name: AUTH_RATE_LIMIT_PER_MINUTE
    group: Sign-in
    default: "20"
    description: >-
      Sign-in attempts allowed per minute from one address. 0 turns the limit
      off.
  - name: COOKIE_SECURE
    group: Sign-in
    default: ""
    description: >-
      true or false. Left out, cookies are marked secure only when
      PUBLIC_URL starts with https, so sign-in works over plain http.
  - name: TRUSTED_PROXY_HOPS
    group: Server
    default: "1"
    description: >-
      How many reverse proxies are in front of Paca. Set to 2 when you put
      your own reverse proxy in front of it.
  - name: STORAGE_PUBLIC_URL
    group: Server
    default: "/storage"
    description: >-
      Where browsers fetch uploaded files. The default follows the address
      in the browser; change it only for a separate storage address.
  - name: AUTOMATION_RUN_RETENTION_DAYS
    group: Features
    default: "0"
    description: >-
      Days to keep the history of automation runs. 0 keeps it forever.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much the realtime hub logs: debug, info, warn or error.
---

# Paca

Paca is a project management app for teams. Plan work on boards and backlogs, run sprints, write docs next to the tasks and automate the busywork. PostgreSQL, Valkey, file storage, the realtime hub and the web app all run inside this one container, with keys made for this install.

## Features

- Projects with boards, backlogs, lists and sprints
- Tasks with custom fields, statuses, labels and comments
- Docs edited together in real time
- Automations and webhooks
- Roles and permissions for teams
- Plugins from Paca's plugin catalog

## How to use

1. Open Paca from your dashboard.
2. Sign in with the admin user name and password from the app's logs, in the box marked CREDENTIALS.
3. Change the password, then create your first project.
4. Invite your team from the settings.

## Before you install

Leave `ADMIN_PASSWORD` empty to get a random password, shown in the app's logs in the box marked CREDENTIALS (with the user name, `admin` unless you change `ADMIN_USERNAME`). If you set it yourself, use at least 8 characters. The account is made on the first start only; later changes of these two settings do nothing.

`PUBLIC_URL` is only used for links Paca hands to webhooks and plugins; the app itself follows the address in your browser. Change `localhost` to your ZimaOS IP, like `http://192.168.1.20:7472`, or to your https domain. The first start takes two or three minutes.

The AI agent runner is not included: it starts sandbox containers through the Docker socket. Everything else from upstream's production setup is inside (PostgreSQL 16, Valkey, RustFS storage, API, realtime hub, web app and gateway). Other settings are in the Variables tab; add them in the app settings and restart.
