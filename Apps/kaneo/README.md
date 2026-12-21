---
site: https://kaneo.app/
source: https://github.com/usekaneo/kaneo
keywords: [project management, kanban, tasks, teams, Jira, Linear, Trello]
screenshots: [Board, Backlog]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DISABLE_REGISTRATION
    group: Users
    default: "false"
    description: >-
      Set true after you signed up, so nobody else can.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, for invites and notifications.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      The mail server port.
  - name: SMTP_SECURE
    group: Email
    default: ""
    description: >-
      Set true for SSL on port 465.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      Who the emails come from.
  - name: GITHUB_CLIENT_ID
    group: GitHub
    default: ""
    description: >-
      GitHub OAuth client ID, for signing in with GitHub.
  - name: GITHUB_CLIENT_SECRET
    group: GitHub
    default: ""
    description: >-
      GitHub OAuth client secret.
  - name: AUTH_SECRET
    group: Advanced
    default: ""
    description: >-
      Empty uses the one made on first start.
---

# Kaneo

Kaneo is a simple project management app. Plan work on boards and lists, track tasks with priorities, labels and due dates, see time spent, and invite your team to workspaces. It can link to GitHub issues. PostgreSQL is built in, so it is one container with nothing else to set up.

## Features

- Kanban boards and list views
- Tasks with priorities, labels, assignees and due dates
- Workspaces and projects for teams
- Time tracking and activity
- GitHub integration and email notifications

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in KANEO_CLIENT_URL with your ZimaOS IP.
2. Open Kaneo right away and sign up. The first account makes the first workspace.
3. Make a project and add tasks.

## Before you install

Set KANEO_CLIENT_URL to the address you open Kaneo at before installing; sign-in only works there.

Sign up right after installing, then set DISABLE_REGISTRATION=true if nobody else should.
