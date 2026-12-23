---
site: https://www.solidping.io
source: https://github.com/fclairamb/solidping
screenshots: [Dashboard, Checks, Check details]
keywords: [uptime, monitoring, status page, ping, alerts, Uptime Kuma, Pingdom]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SP_BASE_URL
    group: Web
    default: ""
    description: >-
      The address people use to open SolidPing, used in links, like
      http://[ZIMAOS-IP-ADDRESS]:7380.
  - name: SP_EGRESS_ALLOW_PRIVATE
    group: Checks
    default: ""
    description: >-
      true lets checks reach addresses on your home network.
---

# SolidPing

SolidPing is an uptime monitor. It checks websites, APIs, ports, DNS, certificates and more on a schedule, shows status pages, and tells you when something goes down.

## Features

- HTTP, TCP, ping, DNS, TLS certificate and many more checks
- Status pages to share
- Alerts by email, Slack, Discord, webhooks and more
- Incidents with history and response times
- Secrets are kept encrypted

## How to use

1. Open the SolidPing log in the ZimaOS app settings and find the First login line.
2. Sign in as admin@solidping.io with that password.
3. Add your first check.

## Before you install

Nothing needs to be set. On first start SolidPing writes a password to its log (the line starts with First login); sign in as `admin@solidping.io` with it. Or type your own in `SP_ADMIN_PASSWORD`.
