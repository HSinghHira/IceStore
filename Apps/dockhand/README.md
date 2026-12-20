---
site: https://dockhand.pro/
source: https://github.com/Finsys/dockhand
keywords: [docker, containers, compose, docker management, Portainer]
screenshots: [Dashboard, Containers, Compose stacks, Compose editor]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: PUID
    group: User
    default: ""
    description: >-
      Run Dockhand as this user ID instead of root, like 1000. Its
      start script fixes the folder owners and Docker socket access.
  - name: PGID
    group: User
    default: ""
    description: >-
      The group ID to go with PUID.
  - name: ENCRYPTION_KEY
    group: Security
    default: ""
    description: >-
      Base64 AES-256 key for stored credentials. Empty uses the key
      Dockhand made on first start in the data folder.
  - name: ORIGIN
    group: Security
    default: ""
    description: >-
      The address behind a reverse proxy, like
      https://dockhand.example.com. Needed for passkeys and for
      uploads through some proxies.
  - name: TRUSTED_ORIGINS
    group: Security
    default: ""
    description: >-
      Comma-separated extra origins allowed to submit forms to
      Dockhand.
  - name: DISABLE_LOCAL_LOGIN
    group: Security
    default: "false"
    description: >-
      true hides the username and password form, leaving only SSO
      and LDAP.
  - name: OIDC_AUTOLOGIN
    group: Security
    default: "false"
    description: >-
      true goes straight to your one OIDC provider instead of the
      login form.
  - name: COOKIE_SECURE
    group: Security
    default: ""
    description: >-
      true or false forces the Secure flag on the session cookie.
      Empty detects it from X-Forwarded-Proto.
  - name: TRUST_FORWARDED_HEADERS
    group: Security
    default: "false"
    description: >-
      true trusts X-Forwarded-For for the client IP. Only behind a
      trusted reverse proxy.
  - name: DISABLE_FRAME_PROTECTION
    group: Security
    default: "false"
    description: >-
      true lets a dashboard you control show Dockhand in an iframe.
  - name: DATABASE_URL
    group: Storage
    default: ""
    description: >-
      A PostgreSQL URL, like postgres://user:pass@host:5432/dockhand.
      Empty uses SQLite in the data folder.
  - name: STACKS_DIR
    group: Storage
    default: ""
    description: >-
      Keep local stack files in a flat STACKS_DIR/stack/ layout
      instead of inside the data folder.
  - name: EXTRA_STACK_ROOTS
    group: Storage
    default: ""
    description: >-
      Colon-separated folders outside the data folder where stack
      files may be read.
  - name: GIT_REPOS_DIR
    group: Storage
    default: ""
    description: >-
      Where Git stacks are cloned. Empty is git-repos in the data
      folder.
  - name: HOST_DATA_DIR
    group: Storage
    default: ""
    description: >-
      The host path of the data folder, used for relative paths in
      stacks. Found by itself; set it only if that fails, like
      /DATA/AppData/dockhand/data.
  - name: HOST_DOCKER_SOCKET
    group: Docker
    default: ""
    description: >-
      Host path of the Docker socket, if it is not found by itself.
  - name: DOCKER_API_VERSION
    group: Docker
    default: ""
    description: >-
      Force a Docker API version for an older Docker, like 1.43.
  - name: COMPOSE_TIMEOUT
    group: Docker
    default: "900"
    description: >-
      Seconds a compose up, down or pull may take.
  - name: DOCKER_STOP_TIMEOUT
    group: Docker
    default: ""
    description: >-
      The least number of seconds to wait for a container to stop.
  - name: SKIP_DF_COLLECTION
    group: Docker
    default: "false"
    description: >-
      true skips disk usage collection, which is slow on some NAS
      systems.
  - name: MINIMUM_RELEASE_AGE_HOURS
    group: Updates
    default: "0"
    description: >-
      Wait until a new image is this many hours old before updating
      containers automatically (0-720).
  - name: REGISTRY_REQUEST_TIMEOUT
    group: Updates
    default: "10"
    description: >-
      Seconds to wait for each registry request in an update check.
  - name: DISABLE_WHATS_NEW
    group: Interface
    default: "false"
    description: >-
      true hides the What's New popup after an update.
  - name: DISABLE_METRICS
    group: Monitoring
    default: "false"
    description: >-
      true stops CPU and memory collection.
  - name: DISABLE_EVENTS
    group: Monitoring
    default: "false"
    description: >-
      true stops container event collection (and the notifications
      based on it).
  - name: EXPORT_METRICS
    group: Monitoring
    default: "false"
    description: >-
      true serves Prometheus metrics at /metrics.
  - name: HTTPS_MODE
    group: HTTPS
    default: "off"
    description: >-
      on makes Dockhand serve https itself. Needs HTTPS_CERT_PATH and
      HTTPS_KEY_PATH inside the data folder, like
      /app/data/certs/cert.pem.
  - name: HTTPS_CERT_PATH
    group: HTTPS
    default: ""
    description: >-
      The certificate file (PEM) inside the container.
  - name: HTTPS_KEY_PATH
    group: HTTPS
    default: ""
    description: >-
      The private key file (PEM) inside the container.
  - name: DNS_RESULT_ORDER
    group: Network
    default: "ipv4first"
    description: >-
      verbatim or ipv6first when the container only has working
      IPv6.
---

# Dockhand

Dockhand is a modern web app for managing Docker. See every container with live CPU and memory, start, stop and update them, write and deploy compose stacks, open a terminal or the logs, browse files inside containers, and manage other Docker hosts from the same page.

## Features

- Containers, images, volumes and networks with live stats
- Compose stacks with an editor, from Git with webhooks and auto-sync
- Terminal, live logs and a file browser for each container
- Several Docker hosts (socket, TCP or the Hawser agent)
- Update checks, vulnerability scans, Restic backups and an activity log
- Users, SSO (OIDC) and LDAP

## How to use

1. Open Dockhand. Your ZimaOS Docker shows up as the first environment.
2. Go to Settings, then Authentication, turn it on and make your admin user.
3. Manage containers and stacks from the dashboard.

## Before you install

Dockhand gets the Docker socket, which means full control of Docker on your ZimaOS, including the apps ZimaOS installed. Changes made in Dockhand to those apps may be undone or confused when ZimaOS manages them again.

Sign-in is off on the first start. Open http://[ZIMAOS-IP-ADDRESS]:7114 straight after installing, go to Settings, then Authentication, turn it on and make your admin user; until then anyone on your network can control Docker through it. Don't open it to the internet without sign-in and a reverse proxy with https.

Dockhand makes its own encryption key in the data folder; back that folder up. It runs as root unless you set PUID and PGID. Dockhand is free for home and personal use under the Business Source License 1.1; business use needs a paid license from Finsys.
