---
site: https://coolify.io
source: https://github.com/coollabsio/coolify
keywords: [paas, deploy, hosting, devops, self-hosted paas, docker, Heroku, Vercel, Netlify]
screenshots: [Dashboard, Application settings, Domains, Server metrics]
services:
  - { name: Dashboard, path: /, icon: globe }
  - { name: Deployed apps (http), path: /, icon: server, port: 7290 }
variables:
  - name: ROOT_USER_EMAIL
    group: First admin
    default: ""
    description: >-
      Make the admin account with this email on first start, instead of in the
      browser. Needs ROOT_USER_PASSWORD too. While both are set, sign-up in
      the browser stays closed.
  - name: ROOT_USER_PASSWORD
    group: First admin
    default: ""
    description: >-
      The password for ROOT_USER_EMAIL. At least 8 characters, with upper and
      lower case letters, a number and a symbol.
  - name: ROOT_USERNAME
    group: First admin
    default: ""
    description: >-
      The name shown for that admin. Leave it out for "Root User".
  - name: DOCKER_ADDRESS_POOL_BASE
    group: Docker inside Coolify
    default: "10.211.0.0/16"
    description: >-
      The address range the networks of your deployed apps get. Change it only
      if your home network uses 10.211.x.x addresses.
  - name: DOCKER_ADDRESS_POOL_SIZE
    group: Docker inside Coolify
    default: "24"
    description: >-
      The size of each of those networks, as a prefix length.
  - name: DOCKER_BIP
    group: Docker inside Coolify
    default: "10.210.0.1/24"
    description: >-
      The address of the default Docker bridge inside Coolify. Change it only
      if your home network uses 10.210.0.x addresses.
  - name: DOCKER_STORAGE_DRIVER
    group: Docker inside Coolify
    default: ""
    description: >-
      The storage driver of the Docker inside Coolify, like overlay2 or
      vfs. Leave it out to let Docker pick.
  - name: PUSHER_HOST
    group: Reverse proxy
    default: ""
    description: >-
      The host name browsers use for live updates. Leave it out to use the
      address the browser is on, which works on your home network and behind
      most reverse proxies.
  - name: PUSHER_PORT
    group: Reverse proxy
    default: ""
    description: >-
      The port browsers use for live updates. Leave it out to use the
      browser's port.
  - name: TERMINAL_HOST
    group: Reverse proxy
    default: ""
    description: >-
      The host name browsers use for the web terminal. Leave it out to use
      the address the browser is on.
  - name: TERMINAL_PORT
    group: Reverse proxy
    default: ""
    description: >-
      The port browsers use for the web terminal. Leave it out to use the
      browser's port.
  - name: TERMINAL_PROTOCOL
    group: Reverse proxy
    default: ""
    description: >-
      ws or wss for the web terminal. Leave it out to follow http or https.
  - name: PHP_MEMORY_LIMIT
    group: Performance
    default: "256M"
    description: >-
      The most memory one Coolify request may use. Raise it, like 512M, if
      big pages fail.
---

# Coolify

Coolify deploys your apps, databases and ready-made services on your own server, like your own Heroku, Netlify or Vercel. Point it at a Git repository, a Dockerfile, a compose file or an image, and it builds, runs and updates it, with domains and free HTTPS certificates through its Traefik proxy. This IceStore version is one ZimaOS app: PostgreSQL, Redis and its own Docker engine are inside, so Coolify and everything it deploys stay in this app's folder and never touch the rest of your ZimaOS. Every install gets its own keys.

## Features

- Deploy from GitHub, GitLab, Bitbucket, Gitea or any Git URL, or from a Docker image
- Builds with Nixpacks, a Dockerfile, Docker Compose or static sites
- One-click services: 400+ apps such as WordPress, n8n, Plausible and Supabase
- PostgreSQL, MySQL, MariaDB, MongoDB, Redis, KeyDB, DragonFly and ClickHouse databases, with scheduled backups to S3
- Domains and Let's Encrypt certificates through Traefik
- Preview deployments for pull requests, webhooks and an API
- Logs, a web terminal, notifications and teams
- Manage other servers over SSH from the same dashboard

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7257` and make your admin account.
2. Under Servers, open localhost and press Validate Server.
3. Make a project, add a resource (an app, a database or a service) and press Deploy.
4. Open your app at `http://<domain>:7290`. For a quick test domain, set the server's Wildcard Domain to `http://[ZIMAOS-IP-ADDRESS].sslip.io`.

## Before you install

Coolify needs at least 2 GB of free memory. It runs its own Docker engine inside this app (the app runs privileged for that), so your deployed apps, their images and volumes live in `/DATA/AppData/coolify/docker` and don't show up as ZimaOS apps. The first start takes two or three minutes. Then open `http://[ZIMAOS-IP-ADDRESS]:7257` and make your admin account right away: the first account made is the admin. To make it ahead instead, set `ROOT_USER_EMAIL` and `ROOT_USER_PASSWORD`.

Deployed apps are served on port 7290 (http) and 7291 (https), because ZimaOS uses 80 and 443 itself. On your home network, give an app a domain like `http://myapp.[ZIMAOS-IP-ADDRESS].sslip.io` and open `http://myapp.[ZIMAOS-IP-ADDRESS].sslip.io:7290`. For real domains from the internet, forward ports 80 and 443 on your router to 7290 and 7291. A port you map for an app or a database inside Coolify is only reachable from inside this app; use a domain through the proxy instead.

Only give Coolify accounts to people you trust: anyone who can deploy in Coolify can run anything on your ZimaOS (the app runs privileged, and deployed apps can mount its folders), the same as Coolify on any server. Update Coolify from the IceStore, not with the Upgrade button inside Coolify (that would try to install a second Coolify inside this one). More settings (the first admin, the Docker address ranges, reverse-proxy addresses) are in the Variables tab and are added in the app settings. Back up `/DATA/AppData/coolify/coolify` and `/DATA/AppData/coolify/state`; Coolify's own backup settings can also send its database to S3.
