---
site: https://kanboard.org
source: https://github.com/kanboard/kanboard
screenshots: [Board]
keywords: [kanban, project management, tasks, boards, Trello]
variables:
  - name: PLUGIN_INSTALLER
    group: Features
    default: "false"
    description: >-
      Set to true to install plugins from the web page.
  - name: REMEMBER_ME_AUTH
    group: Sign-in
    default: "true"
    description: >-
      Set to false to hide "Remember me" on the sign-in page.
  - name: SESSION_DURATION
    group: Sign-in
    default: "0"
    description: >-
      Seconds a sign-in lasts. 0 lasts until the browser closes.
  - name: BRUTEFORCE_LOCKDOWN
    group: Sign-in
    default: "6"
    description: >-
      Failed sign-ins before the account is locked for a while.
  - name: REVERSE_PROXY_AUTH
    group: Sign-in
    default: "false"
    description: >-
      Set to true to trust the user name your reverse proxy sends in REMOTE_USER.
  - name: MAIL_CONFIGURATION
    group: Email (SMTP)
    default: "true"
    description: >-
      Set to false to hide the email settings on the web page.
  - name: MAIL_TRANSPORT
    group: Email (SMTP)
    default: "mail"
    description: >-
      Set to smtp to send email through your mail server.
  - name: MAIL_SMTP_HOSTNAME
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com.
  - name: MAIL_SMTP_PORT
    group: Email (SMTP)
    default: "25"
    description: >-
      The mail server port.
  - name: MAIL_SMTP_ENCRYPTION
    group: Email (SMTP)
    default: ""
    description: >-
      ssl or tls, or empty for none.
  - name: MAIL_SMTP_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server user name.
  - name: MAIL_SMTP_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server password.
  - name: MAIL_FROM
    group: Email (SMTP)
    default: "notifications@kanboard.local"
    description: >-
      The address emails come from.
  - name: LDAP_AUTH
    group: LDAP
    default: "false"
    description: >-
      Set to true to sign in with your LDAP or Active Directory server.
  - name: LDAP_SERVER
    group: LDAP
    default: ""
    description: >-
      Your LDAP server, like ldap.example.com.
  - name: LDAP_USER_BASE_DN
    group: LDAP
    default: ""
    description: >-
      Where users are found, like ou=people,dc=example,dc=com.
  - name: LDAP_USER_FILTER
    group: LDAP
    default: ""
    description: >-
      The user search filter, like (uid=%s).
  - name: LOG_DRIVER
    group: Logs
    default: "system"
    description: >-
      system, stdout, stderr, file or syslog.
---

# Kanboard

Kanboard is a small, no-nonsense project manager built around kanban boards. Put tasks in columns, drag them along as work moves and keep the number of things in progress low.

## Features

- Boards with columns, swimlanes and limits on work in progress
- Tasks with subtasks, due dates, comments, files and time tracking
- Automatic actions, like closing a task when it reaches a column
- Calendar, Gantt chart, search and filters
- Users, groups, two-factor sign-in and LDAP
- Plugins and a JSON-RPC API

## How to use

1. Sign in with `admin` / `admin` and change the password at once.
2. Create a project and add your columns.
3. Add tasks and drag them across the board as you work.

## Before you install

Kanboard starts with its well-known login, `admin` / `admin`. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7297` right after installing and change the password (the avatar in the top right, then My profile > Change password). Email, LDAP, sign-in rules and plugin installs are in the Variables tab and are added in the app settings. Everything is kept in `/DATA/AppData/kanboard/data`; back it up. The app is ready a few seconds after it starts.
