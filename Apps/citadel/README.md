---
site: https://citadelplane.com/
source: https://github.com/Citadel-P/Citadel
screenshots: [Dashboard, Containers, Stack files, Container stats]
keywords: [docker, containers, compose, stacks, dashboard, backups, swarm, Portainer, Dockge]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: CITADEL_PASSWORDS_MINIMUM_LENGTH
    group: Sign-in
    default: "15"
    description: >-
      Shortest password allowed, 8 to 128.
  - name: CITADEL_MFA_POLICY
    group: Sign-in
    default: "Optional"
    description: >-
      Two-factor sign-in rule: Optional or a stronger policy.
  - name: CITADEL_JWT_ACCESS_TOKEN_LIFETIME_MINUTES
    group: Sign-in
    default: "15"
    description: >-
      How long an access token lasts, in minutes.
  - name: CITADEL_JWT_REFRESH_TOKEN_LIFETIME_DAYS
    group: Sign-in
    default: "30"
    description: >-
      How long you stay signed in, in days.
  - name: CITADEL_UPDATE_CHECKS_ENABLED
    group: Server
    default: "true"
    description: >-
      Set to false to turn off checks for new Citadel releases.
  - name: CITADEL_HTTP_OPENAPI_ENABLED
    group: Server
    default: "false"
    description: >-
      Set to true to show the API reference pages.
  - name: CITADEL_STATS_POLL_INTERVAL_SECONDS
    group: Server
    default: "10"
    description: >-
      How often to collect container metrics, in seconds.
  - name: CITADEL_STATS_FLUSH_INTERVAL_SECONDS
    group: Server
    default: "60"
    description: >-
      How often to save collected metrics, in seconds.
  - name: CITADEL_SCRIPTS_ENABLED
    group: Server
    default: "true"
    description: >-
      Set to false to turn off scripts.
  - name: CITADEL_SCRIPTS_MAX_PARALLEL_RUNS
    group: Server
    default: "4"
    description: >-
      Most scripts run at the same time on this server.
  - name: CITADEL_HTTP_ALLOWED_HOSTS
    group: Server
    default: ""
    description: >-
      Semicolon-separated host names Citadel answers to. Leave it out to answer on any address.
---

# Citadel

Citadel is a dashboard for running Docker. See every container with its health, CPU and memory, follow logs, open a terminal, and deploy Compose stacks from Git or a web editor with releases you can roll back. It can also back up volumes, run scripts, build images and send alerts, and it can manage more Docker hosts through agents. PostgreSQL 19 is inside the app.

## Features

- Containers with health, live stats, logs and a terminal
- Compose stacks from Git or the web editor, with rollbacks
- Variables and secrets kept out of your Compose files
- Volume backups to S3, Backblaze and other storage
- Alerts, activity history and dashboards
- More Docker hosts and Swarm clusters through agents

## How to use

1. Open Citadel from your dashboard.
2. Create the first administrator account.
3. Open Platforms to see this ZimaOS and its containers, or adopt your running stacks.

## Before you install

Citadel needs your ZimaOS address: set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7482` with your IP, or signing out fails. It gets the Docker socket, so it controls every container on your ZimaOS, including store apps, and reads your disk (read-only) for host stats. Create the first administrator account as soon as it starts. PostgreSQL 19 runs inside the app and keeps everything in the data folder.
