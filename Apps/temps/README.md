---
site: https://temps.sh
source: https://github.com/gotempsh/temps
screenshots: [Projects, Deployments, Databases, Web analytics]
keywords: [deployment, paas, git deploy, web analytics, error tracking, uptime monitoring, logs, Vercel, Heroku, Sentry, PostHog, Coolify]
services:
  - { name: Console, path: /, icon: globe }
  - { name: Deployed apps (http), path: /, icon: server, port: 8545 }
variables:
  - name: TEMPS_DISABLE_HTTPS_REDIRECT
    group: Server
    default: "true"
    description: >-
      Your deployed apps are not sent from http to https. Set to false once
      ports 80 and 443 on your router reach 8545 and 8546 and your domains
      have certificates.
  - name: TEMPS_ADMIN_ALLOWED_HOSTS
    group: Server
    default: ""
    description: >-
      Host names the console answers to, separated by commas, like
      temps.example.com. Leave it out to answer on any address.
  - name: TEMPS_SCREENSHOT_PROVIDER
    group: Features
    default: ""
    description: >-
      How Temps takes the preview pictures of your deployments: local,
      remote or noop (off).
  - name: TEMPS_CLOUD_ENROLLMENT_CODE
    group: Features
    default: ""
    description: >-
      A one-time code from the Temps Cloud console that links this server
      to Temps Cloud on its first start. Leave it out for a fully
      self-hosted server.
  - name: TEMPS_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much Temps writes to the app log: trace, debug, info, warn or
      error.
---

# Temps

Temps deploys your apps from Git and runs everything around them on your own server: databases, web analytics, error tracking, logs, traces, uptime checks, email and an AI gateway. It replaces Vercel, Sentry, PostHog, Pingdom and Resend with one app. This IceStore version is one container with PostgreSQL (TimescaleDB) and ClickHouse inside; your apps and databases run as containers next to it.

## Features

- Git push to deploy, with preview URLs for branches and zero-downtime rollouts, from your Dockerfile, Docker Compose file or auto-detected
- Managed PostgreSQL, Redis, MongoDB, MariaDB and S3 storage, with backups
- Custom domains and Let's Encrypt certificates
- Web analytics, funnels and session replay
- Error tracking (Sentry compatible), logs, traces and metrics
- Uptime and cron monitors with alerts
- Transactional email, an AI gateway and sandboxes for coding agents
- Import from Coolify, Dokploy, CapRover, Portainer and plain Docker

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:8544` and sign in with `ADMIN_EMAIL` and the password from the app log (box marked CREDENTIALS).
2. In Settings, set the external URL to `http://[ZIMAOS-IP-ADDRESS]:8544` with your ZimaOS IP, and connect GitHub or GitLab.
3. Make a service from your repository and press Deploy.
4. Give it a domain. Your deployed apps answer on port 8545 (http) and 8546 (https).

## Before you install

Put your own email in `ADMIN_EMAIL`. Leave `ADMIN_PASSWORD` blank and a password is made on the first start; it is in the app log, in the box marked CREDENTIALS. The first start takes two or three minutes. After you sign in, set the external URL in Temps' Settings to `http://[ZIMAOS-IP-ADDRESS]:8544` with your ZimaOS IP, like `http://192.168.1.20:8544`; your deployed apps send their analytics, errors and logs there.

Temps gets the Docker socket, so it has full control of Docker on your server. It runs your apps, databases and sandboxes as containers on the `temps-docker-workloads` network next to it. Because ZimaOS uses ports 80 and 443 itself, your deployed apps answer on 8545 (http) and 8546 (https). For domains from the internet and Let's Encrypt certificates, forward ports 80 and 443 on your router to 8545 and 8546.

Update Temps from the IceStore, not with the Update button inside Temps. More settings are in the Variables tab; add them in the app settings.
