---
site: https://github.com/Quenary/tugtainer
source: https://github.com/Quenary/tugtainer
screenshots: [Containers, Images, Host dashboard, Settings]
keywords: [docker, updates, containers, auto update, watchtower, monitoring, prune]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      critical, error, warning, info, debug or trace.
  - name: AGENT_SECRET
    group: Security
    default: ""
    description: >-
      The secret between Tugtainer and its agents. Empty: made on first
      start and kept in the data folder.
  - name: JWT_SECRET_KEY
    group: Security
    default: ""
    description: >-
      Signs sign-ins. Empty: made on first start and kept, so you stay
      signed in after a restart.
  - name: ACCESS_TOKEN_LIFETIME_MIN
    group: Security
    default: "5"
    description: >-
      Minutes an access token lasts.
  - name: REFRESH_TOKEN_LIFETIME_MIN
    group: Security
    default: "43200"
    description: >-
      Minutes a sign-in lasts in total.
  - name: HTTPS
    group: Security
    default: "false"
    description: >-
      true uses strict cookies; then you can only sign in over HTTPS.
  - name: DISABLE_AUTH
    group: Security
    default: "false"
    description: >-
      true turns the sign-in off. Only do this behind a proxy that asks
      for one.
  - name: AGENT_ENABLED
    group: Hosts
    default: "true"
    description: >-
      false turns off the built-in agent for this server.
  - name: AGENT_ALLOW_NETWORKS
    group: Hosts
    default: ""
    description: >-
      Networks remote agents may be on, like 192.168.1.0/24.
---

# Tugtainer

Tugtainer keeps your Docker containers up to date. It checks for new images on a schedule, updates the containers you pick, and shows logs and health, all from a web page with a sign-in.

## Features

- Check only or auto-update, per container
- Schedules with crontab lines
- Notifications when updates are found
- Restarts containers that turn unhealthy
- Image pruning by hand or on a schedule
- Several hosts and Docker Swarm

## How to use

1. Open the Tugtainer log in the ZimaOS app settings and copy the setup code.
2. Open Tugtainer within 5 minutes and set your password with that code.
3. Pick which containers to check or update.

## Before you install

Nothing needs to be set. On first start Tugtainer writes a one-time setup code to its log; open the app within 5 minutes and set your password with it. It uses the Docker socket to update containers.
