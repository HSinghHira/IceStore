---
site: https://www.theideon.com
source: https://github.com/3xpyth0n/ideon
screenshots: [Canvas, Editing together, Home, Add a block]
keywords: [canvas, whiteboard, notes, mind map, collaboration, Miro, Milanote, Obsidian Canvas]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for invitations and password resets.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      SMTP port, like 587.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      SMTP user.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SMTP_FROM_EMAIL
    group: Email
    default: ""
    description: >-
      Sender address.
  - name: SMTP_FROM_NAME
    group: Email
    default: ""
    description: >-
      Sender name.
  - name: SMTP_USE_TLS
    group: Email
    default: "true"
    description: >-
      Use TLS.
  - name: OIDC_ISSUER
    group: Sign-in
    default: ""
    description: >-
      OIDC provider address; with OIDC_CLIENT_ID and OIDC_CLIENT_SECRET
      turns on single sign-on.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      OIDC client ID.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      OIDC client secret.
  - name: AUTH_PROXY_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      Sign in from trusted reverse-proxy headers.
  - name: AUTH_PROXY_SECRET
    group: Sign-in
    default: ""
    description: >-
      Secret the proxy sends in X-Proxy-Secret.
  - name: GIT_ALLOWED_HOSTS
    group: Blocks
    default: ""
    description: >-
      Internal Git hosts allowed for repository blocks, comma separated.
  - name: PLANTUML_SERVER_URL
    group: Blocks
    default: ""
    description: >-
      A PlantUML server for PlantUML blocks.
  - name: SHELL_MAX_SESSIONS
    group: Blocks
    default: "2"
    description: >-
      Most shell sessions per project.
  - name: LOG_LEVEL
    group: General
    default: "info"
    description: >-
      debug, info, warn, error or fatal.
  - name: SECRET_KEY
    group: General
    default: ""
    description: >-
      Made on the first start. Never change it afterwards: it also
      encrypts stored secrets.
---

# Ideon

Ideon is a visual workspace on an infinite canvas. Put notes, links, files, code snippets, Git repository stats, checklists, sketches and diagrams side by side, connect them, and edit together in real time. Projects can be shared with your team or by link, and it keeps a history of changes. PostgreSQL is built in, so it runs as one container.

## Features

- Infinite canvas with notes, links, files, code, checklists and diagrams
- Real-time editing together
- Git repository blocks with stats
- Share projects with your team or by link
- Version history
- Email, OIDC and proxy sign-in
- PostgreSQL built in

## How to use

1. Open Ideon and create the super-admin account.
2. Create a project and add blocks to its canvas.
3. Invite your team from the settings, or share a project by link.

## Before you install

**Set `APP_URL` before you install**: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. Ideon sends every page to that address, so until it is set the app shows only a page that says what to do. Then open `http://[ZIMAOS-IP-ADDRESS]:7948` right away and create the **super-admin account** (the first person to open it makes it). PostgreSQL runs inside the container; the database password and `SECRET_KEY` are made on the first start and kept in `/data/secrets.env`.
