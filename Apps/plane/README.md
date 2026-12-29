---
site: https://plane.so
source: https://github.com/makeplane/plane
screenshots: [Board, Timeline, Analytics, Cycles]
keywords: [project management, issues, kanban, sprints, roadmap, Jira, Linear, Asana]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: FILE_SIZE_LIMIT
    group: Uploads
    default: "5242880"
    description: >-
      Largest file people can upload, in bytes. 5242880 is 5 MB.
  - name: GUNICORN_WORKERS
    group: Server
    default: "1"
    description: >-
      How many API worker processes run. Raise it for big teams if you have spare memory.
  - name: API_KEY_RATE_LIMIT
    group: Server
    default: "60/minute"
    description: >-
      How many API requests one API key may make.
  - name: AUTHENTICATION_RATE_LIMIT
    group: Server
    default: "10/minute"
    description: >-
      How many sign-in attempts one address may make.
  - name: WEBHOOK_ALLOWED_IPS
    group: Webhooks
    default: ""
    description: >-
      Home network addresses webhooks may call, comma separated, like 192.168.1.0/24. Plane blocks private addresses unless listed here.
  - name: WEBHOOK_ALLOWED_HOSTS
    group: Webhooks
    default: ""
    description: >-
      Host names webhooks may call even though they point to a private address, comma separated.
  - name: TRUSTED_PROXIES
    group: Server
    default: "0.0.0.0/0"
    description: >-
      Addresses of reverse proxies whose forwarded client address Plane trusts.
---

# Plane

Plane is an open source project tracker, like Jira or Linear. Plan work as issues on boards, lists or calendars, group it into cycles and modules, and write notes and specs in pages. PostgreSQL, Redis and file storage run inside the app.

## Features

- Issues with board, list, calendar, spreadsheet and Gantt views
- Cycles for sprints and modules for bigger pieces of work
- Pages for notes and specs, edited together live
- Workspaces, projects, labels, states and filters
- Import from Jira, GitHub and Linear, plus a REST API and webhooks

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Open Plane's admin page at /god-mode and make the instance admin.
3. Go back to the main page, make your workspace and invite your team.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7789`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7789`. After the first start, open `/god-mode` on that address right away and make the instance admin, because the first person to open it becomes the admin. PostgreSQL, Redis and file storage run inside the app, so give it at least 2 GB of memory. Email for invites is set up on the `/god-mode` page.
