---
site: https://kuvasz-uptime.dev
source: https://github.com/kuvasz-uptime/kuvasz
screenshots: [Dashboard, Monitor details, Integrations, Status page]
keywords: [uptime, monitoring, status page, SSL, alerts, Uptime Kuma, Pingdom, UptimeRobot]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ENABLE_AUTH
    group: General
    default: "true"
    description: >-
      false turns sign-in off.
  - name: ADMIN_API_KEY
    group: General
    default: ""
    description: >-
      API key for the REST API, at least 16 characters.
  - name: ADMIN_MCP_API_KEY
    group: General
    default: ""
    description: >-
      API key for the MCP server, at least 16 characters.
  - name: JAVA_TOOL_OPTIONS
    group: General
    default: "-Xms64M -Xmx192M"
    description: >-
      Java memory settings.
---

# Kuvasz

Kuvasz watches your websites and services and tells you when they go down. It checks HTTP(S) endpoints, ports, ping, DNS, Docker containers and push heartbeats, warns you before SSL certificates and domains expire, and keeps incidents, uptime history and public status pages. Alerts go to email, Slack, Discord, Telegram, PagerDuty, ntfy and more. PostgreSQL is built in, so it runs as one container.

## Features

- HTTP(S), port, ping, DNS, Docker and heartbeat monitors
- SSL certificate and domain expiry checks
- Incidents, uptime history and maintenance windows
- Public status pages
- Alerts to email, Slack, Discord, Telegram, PagerDuty, ntfy and more
- Monitors as code in kuvasz.yml, REST API and MCP server
- PostgreSQL built in

## How to use

1. Open Kuvasz and sign in with the user and password from the app log.
2. Click New monitor and add the addresses to watch.
3. Set up alerts under Integrations, and a status page if you want one.

## Before you install

Sign in with the **user and password from the CREDENTIALS box in the app log** (made on the first start; set `ADMIN_PASSWORD` to pick your own, at least 12 characters). PostgreSQL runs inside the container. Monitors, alerts and settings can also be kept in `/DATA/AppData/kuvasz/config/kuvasz.yml` ([reference](https://kuvasz-uptime.dev/setup/configuration/)); the first start writes an empty one. Docker container monitors need the Docker socket, which this app doesn't mount.
