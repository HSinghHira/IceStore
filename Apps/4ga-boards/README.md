---
site: https://4gaboards.com
source: https://github.com/RARgames/4gaBoards
screenshots: [Board, Projects and tasks, Board menu]
keywords: [kanban, boards, project management, tasks, Trello, PLANKA, Wekan]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DEFAULT_ADMIN_USERNAME
    group: First admin
    default: "admin"
    description: >-
      User name of the first admin.
  - name: DEFAULT_ADMIN_NAME
    group: First admin
    default: "Admin"
    description: >-
      Display name of the first admin.
  - name: DEFAULT_REGISTRATION_ENABLED
    group: Sign-up
    default: "true"
    description: >-
      Let people make their own accounts.
  - name: DEFAULT_LOCAL_REGISTRATION_ENABLED
    group: Sign-up
    default: "true"
    description: >-
      Allow sign-up with email and password.
  - name: DEFAULT_SSO_REGISTRATION_ENABLED
    group: Sign-up
    default: "true"
    description: >-
      Allow sign-up with single sign-on.
  - name: DEFAULT_ALLOWED_REGISTER_DOMAINS
    group: Sign-up
    default: ""
    description: >-
      Only allow these email domains, separated by ;.
  - name: GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google sign-in client ID.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google sign-in client secret.
  - name: GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      GitHub sign-in client ID.
  - name: GITHUB_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub sign-in client secret.
  - name: OIDC_ISSUER_URL
    group: Sign-in
    default: ""
    description: >-
      OIDC provider address.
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
  - name: SYSTEM_NOTIFICATIONS_DISABLED
    group: General
    default: "false"
    description: >-
      true stops checking upstream's notification service.
  - name: TRUST_PROXY
    group: General
    default: ""
    description: >-
      Set when running behind a reverse proxy.
  - name: SECRET_KEY
    group: General
    default: ""
    description: >-
      Made on the first start; set your own only to replace it.
---

# 4ga Boards

4ga Boards is a kanban board app that updates in real time for everyone on the board. Organise projects into boards, lists and cards with labels, due dates, tasks, comments, attachments and time tracking, and see it all from a dashboard. It has a fast, dark interface with keyboard shortcuts, Trello import, Markdown, and sign-in with Google, GitHub, Microsoft or OIDC. PostgreSQL is built in, so it runs as one container.

## Features

- Projects, boards, lists and cards that update live for everyone
- Labels, due dates, tasks, comments, attachments and time tracking
- Dashboard and list views, filters and keyboard shortcuts
- Import from Trello and 4ga Boards exports
- Google, GitHub, Microsoft and OIDC sign-in
- PostgreSQL built in

## How to use

1. Open 4ga Boards and sign in with the admin user and password from the app log.
2. Add a project, then boards, lists and cards.
3. Invite your team under Users in the settings.

## Before you install

**Set `BASE_URL` before you install**: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. 4ga Boards builds its links from it; until it is set, it only works at `http://localhost:7950`. Sign in with the **admin user and password from the CREDENTIALS box in the app log** (made on the first start; upstream's fallback is demo/demo). PostgreSQL runs inside the container.
