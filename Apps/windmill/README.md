---
site: https://www.windmill.dev
source: https://github.com/windmill-labs/windmill
screenshots: [Flow editor, Script editor, App builder]
keywords: [workflows, automation, scripts, internal tools, low-code, scheduler, Retool, Airflow, Zapier]
services:
  - { name: Web app, path: /, icon: code }
variables:
  - name: BASE_URL
    group: Server
    default: ""
    description: >-
      The address you open Windmill at, like http://192.168.1.20:7519.
      Used in webhook links and emails.
  - name: NUM_WORKERS
    group: Workers
    default: "1"
    description: >-
      Jobs that run at the same time in this container.
  - name: WORKER_GROUP
    group: Workers
    default: "default"
    description: >-
      The worker group the built-in worker belongs to.
  - name: RUST_LOG
    group: Logs
    default: "info"
    description: >-
      Log level: error, warn, info or debug.
  - name: JSON_FMT
    group: Logs
    default: "false"
    description: >-
      Set to true to write logs as JSON.
---

# Windmill

Windmill is a developer platform for internal tools. Write a script in Python, TypeScript, Go, Bash, SQL and more, and Windmill gives it a form, an API and a schedule; chain scripts into flows and build apps on top. It is an open source alternative to Retool, Airflow and Zapier. This app runs the server and one worker together, with PostgreSQL inside.

## Features

- Scripts in many languages with a web editor and auto UI
- Flows with branches, loops, retries and approvals
- Low-code app builder for internal tools
- Schedules, webhooks and an HTTP API for everything
- Resources and secrets for databases and services

## How to use

1. Open Windmill from your dashboard.
2. Sign in with `admin@windmill.dev` and `changeme`, then set your own email and password.
3. Make a workspace and write your first script.

## Before you install

Nothing has to be set first. Windmill starts with its own default superadmin, `admin@windmill.dev` / `changeme`: sign in at `http://[ZIMAOS-IP-ADDRESS]:7519` right after installing and set your own email and password. PostgreSQL and its password are made on the first start in `/DATA/AppData/windmill/data`. The first start takes about five minutes, and the first run of a script in a new language downloads its tools into the cache. Upstream's Caddy, extra workers and the code-completion (LSP) service are left out. More settings are in the Variables tab and are added in the app settings.
