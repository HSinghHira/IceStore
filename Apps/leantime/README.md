---
site: https://leantime.io/
source: https://github.com/Leantime/leantime
keywords: [project management, tasks, kanban, adhd, goals, Asana, Jira, Monday]
screenshots: [My work, Project dashboard, Kanban, Milestones timeline]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LEAN_SITENAME
    group: General
    default: "Leantime"
    description: >-
      The name shown in the app.
  - name: LEAN_LANGUAGE
    group: General
    default: "en-US"
    description: >-
      Default language.
  - name: LEAN_DEFAULT_TIMEZONE
    group: General
    default: "America/Los_Angeles"
    description: >-
      Default time zone.
  - name: LEAN_SESSION_SECURE
    group: General
    default: "false"
    description: >-
      Set true when Leantime is served over https.
  - name: LEAN_EMAIL_RETURN
    group: Email
    default: ""
    description: >-
      Who the emails come from.
  - name: LEAN_EMAIL_USE_SMTP
    group: Email
    default: "false"
    description: >-
      Set true to send through your mail server.
  - name: LEAN_EMAIL_SMTP_HOSTS
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: LEAN_EMAIL_SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: LEAN_EMAIL_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: LEAN_EMAIL_SMTP_PORT
    group: Email
    default: ""
    description: >-
      The mail server port.
  - name: LEAN_EMAIL_SMTP_SECURE
    group: Email
    default: ""
    description: >-
      STARTTLS, SSL or empty.
  - name: LEAN_OIDC_ENABLE
    group: Sign-in
    default: "false"
    description: >-
      Set true to sign in with OpenID Connect.
  - name: LEAN_OIDC_PROVIDER_URL
    group: Sign-in
    default: ""
    description: >-
      Your OpenID Connect server.
  - name: LEAN_OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID.
  - name: LEAN_OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret.
---

# Leantime

Leantime is a project management app that keeps things simple. Plan with goals, ideas and milestones, manage tasks on boards, tables, lists or a timeline, track time, and keep docs and retrospectives with the project. It is designed to be friendly for people with ADHD and dyslexia. MariaDB is built in.

## Features

- Tasks on kanban, table, list and calendar views
- Milestones, Gantt timeline and goals
- Time tracking and timesheets
- Idea boards, docs, wikis and retrospectives
- Teams, clients and many languages

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in LEAN_APP_URL with your ZimaOS IP.
2. Open Leantime right away; the install page makes your admin account.
3. Make your first project.

## Before you install

Set LEAN_APP_URL to the address you open Leantime at before installing.

The first visit runs Leantime's install page, which makes the admin account; do it right after installing. The database is already connected.
