---
source: https://github.com/bunkerity/bunkerweb
keywords: [waf, web application firewall, security, reverse proxy, nginx, Cloudflare]
screenshots: [Dashboard, Services, New service (easy mode), Setup wizard]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: USE_REDIS
    group: Services
    default: "yes"
    description: >-
      Run the built-in Redis for bans and reports.
  - name: USE_CROWDSEC
    group: Services
    default: "no"
    description: >-
      Set to yes to run the built-in CrowdSec.
  - name: SERVICE_UI
    group: Services
    default: "yes"
    description: >-
      Run the web UI.
  - name: SERVICE_SCHEDULER
    group: Services
    default: "yes"
    description: >-
      Run the scheduler.
  - name: SERVICE_API
    group: Services
    default: "no"
    description: >-
      Run the API. Keep it off unless you need it.
  - name: HIDE_SERVICE_LOGS
    group: Logs
    default: ""
    description: >-
      Services to hide in the log, comma separated (api,
      bunkerweb, redis, scheduler, ui, nginx.access, ...).
  - name: REDIS_MAXMEMORY
    group: Services
    default: "256mb"
    description: >-
      Memory for the built-in Redis.
  - name: SERVER_NAME
    group: Sites
    default: ""
    description: >-
      Domains to serve, separated by spaces, when you set up
      sites with variables instead of the UI.
  - name: MULTISITE
    group: Sites
    default: "no"
    description: >-
      Set to yes to give each domain its own settings.
---

# BunkerWeb

BunkerWeb is an open-source web application firewall built on NGINX. Put it in front of the web apps you open to the internet and it acts as their reverse proxy, with HTTPS from Let's Encrypt, ModSecurity and the OWASP Core Rule Set, bad-bot and bad-behavior blocking, rate limits, country rules, an antibot challenge and many more protections. A web UI shows requests, blocks and bans and lets you add a service for each site. This is upstream's all-in-one image: BunkerWeb, the scheduler, the web UI and Redis in one container. The core is free; a paid PRO plan adds more plugins.

## Features

- Reverse proxy with automatic HTTPS (Let's Encrypt)
- ModSecurity with the OWASP Core Rule Set
- Bad-bot, bad-behavior and DNSBL blocking
- Rate limits, country rules and antibot challenges
- Web UI with requests, reports and bans
- One service per site, in easy, advanced or raw mode

## How to use

1. Open the setup wizard and create the admin account.
2. Enter the domain the web UI should use and finish the wizard.
3. Forward router ports 80 and 443 to 7254 and 7255.
4. Add a service for each site you want to protect.

## Before you install

BunkerWeb protects sites you open to the internet: you need a domain and router ports 80 and 443 forwarded to 7254 and 7255.
