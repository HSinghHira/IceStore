---
site: https://rapidforge.io
source: https://github.com/rapidforge-io/rapidforge
screenshots: [Block with webhooks, Key-value store]
keywords: [webhooks, cron, scripts, automation, bash, lua, scheduled tasks, n8n]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: RF_DOMAIN
    group: Web
    default: "localhost"
    description: >-
      The host name used in webhook links it shows you.
  - name: RF_TERM
    group: Features
    default: "false"
    description: >-
      true turns on the web terminal page. It gives a shell inside the
      container.
  - name: RF_ERROR_REPORT
    group: Logs
    default: ""
    description: >-
      A Sentry link to send errors to.
---

# RapidForge

RapidForge turns Bash and Lua scripts into webhooks, scheduled tasks and simple web pages. Group them in blocks, keep secrets in its credential store, and watch every run in the event log.

## Features

- Webhooks that run a script on each request
- Scheduled tasks with cron
- Simple pages with forms that call your scripts
- A key-value store and encrypted credentials
- Event logs for every run
- Users and an MCP server for AI tools

## How to use

1. Open the RapidForge log in the ZimaOS app settings and copy the admin password.
2. Open RapidForge and sign in as admin.
3. Make a block, then add a webhook, page or periodic task.

## Before you install

Nothing needs to be set. On first start RapidForge makes an admin password and writes it to its log.
