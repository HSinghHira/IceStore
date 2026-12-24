---
site: https://docs.pikoci.com
source: https://github.com/PikoCI/pikoci
screenshots: [Pipeline graph, Build output, Approval gate, Audit log]
keywords: [ci, cd, continuous integration, pipelines, build server, automation, Jenkins, Concourse, Drone, GitHub Actions]
services:
  - { name: Web UI, path: /, icon: globe }
variables:
  - name: JWT_SECRET
    group: Server
    default: ""
    description: >-
      Key that signs sign-in sessions and worker tokens. Made on first start
      and kept in the data folder; changing it signs everyone out.
  - name: EXTERNAL_URL
    group: Server
    default: ""
    description: >-
      The address people use, like https://ci.example.com. Needed for sign-
      in with OAuth providers behind a proxy.
  - name: SESSION_LIFETIME
    group: Server
    default: "0"
    description: >-
      How long a sign-in lasts, like 24h or 7d. 0 means it never runs out.
  - name: CONCURRENCY
    group: Worker
    default: "1"
    description: >-
      How many jobs the built-in worker runs at the same time.
  - name: RUN_WORKER
    group: Worker
    default: "true"
    description: >-
      Set to false to run jobs only on separate workers.
  - name: DEFAULT_CHECK_INTERVAL
    group: Worker
    default: "@every 1m"
    description: >-
      How often resources without their own check_interval are checked.
  - name: DB_SYSTEM
    group: Database
    default: "sqlite"
    description: >-
      sqlite (built in), mysql or postgresql. For mysql or postgresql also
      set DB_HOST, DB_PORT, DB_USER, DB_PASSWORD and DB_NAME.
  - name: DB_HOST
    group: Database
    default: ""
    description: >-
      Database server for mysql or postgresql.
  - name: DB_PORT
    group: Database
    default: ""
    description: >-
      Database port for mysql or postgresql.
  - name: DB_USER
    group: Database
    default: ""
    description: >-
      Database user for mysql or postgresql.
  - name: DB_PASSWORD
    group: Database
    default: ""
    description: >-
      Database password for mysql or postgresql.
  - name: DB_NAME
    group: Database
    default: "/data/pikoci.db"
    description: >-
      Database name, or the file path for sqlite.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
---

# PikoCI

PikoCI is a small continuous integration and delivery server that runs as one program. You write pipelines in HCL with resources (git, cron, images) and jobs, and PikoCI checks the resources, runs the jobs on its built-in worker, in Docker or on your own runners, and shows every build in a web UI.

## Features

- Pipelines in HCL with resources, jobs and triggers
- Built-in worker; jobs run on the host or in Docker containers
- Pipeline graph and live build output in the browser
- Approval gates, pause and resource pinning
- Teams, roles, API tokens and an audit log
- Secrets from files or Vault

## How to use

1. Open PikoCI from your dashboard.
2. Sign in as admin with the password from the app's logs, in the box marked CREDENTIALS, and set a new password.
3. Make a pipeline in the web UI, or with the pikoci command line, and trigger a job.

## Before you install

Leave `ADMIN_PASSWORD` empty to get a random one; it is printed in the app's logs in the box marked CREDENTIALS. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7564` as `admin`, and PikoCI asks you to set a new password. The Docker socket is shared with PikoCI so jobs can run in containers, which means a pipeline can control Docker on your server: only run pipelines you trust, or remove the socket in the app settings to use only the host runner. Every other setting is optional and listed in the Variables tab.
