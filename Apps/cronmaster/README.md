---
source: https://github.com/fccview/cronmaster
screenshots: [Cron jobs, Job logs]
keywords: [cron, crontab, scheduler, scheduled tasks, scripts, automation, job runner, Cronicle]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: HOST_CRONTAB_USER
    group: Cron
    default: "root"
    description: >-
      Comma-separated users whose crontabs are shown, like root,casaos.
  - name: EXECUTION_SHELL
    group: Cron
    default: ""
    description: >-
      The shell used for Run now, like /bin/bash. Empty uses each user's own shell.
  - name: STRICT_EXECUTION_USER
    group: Cron
    default: "false"
    description: >-
      Set to true so Run now fails when the job's user is not on the host, instead of running it as root.
  - name: MAX_LOG_AGE_DAYS
    group: Logs
    default: "30"
    description: >-
      Days to keep job logs.
  - name: MAX_LOGS_PER_JOB
    group: Logs
    default: "50"
    description: >-
      The most log files kept for each job.
  - name: SESSION_MAX_AGE_DAYS
    group: Sign-in
    default: "30"
    description: >-
      Days a sign-in stays valid.
  - name: AUTH_MAX_LOGIN_ATTEMPTS
    group: Sign-in
    default: ""
    description: >-
      Wrong passwords allowed from one client before it is locked out. Only use it behind a reverse proxy that sets X-Forwarded-For.
  - name: AUTH_LOCKOUT_MINUTES
    group: Sign-in
    default: "15"
    description: >-
      How long that lockout lasts, in minutes.
  - name: API_KEY
    group: Sign-in
    default: ""
    description: >-
      A key for the REST API under /api. The web page still uses the password.
  - name: SSO_MODE
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      Set to oidc to turn on single sign-on.
  - name: APP_URL
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      The address you open Cronmaster at, like http://192.168.1.20:7604. Needed for single sign-on.
  - name: OIDC_ISSUER
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      Your sign-in provider's issuer address.
  - name: OIDC_CLIENT_ID
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      The client id from your provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      The client secret from your provider, for confidential clients.
  - name: OIDC_USER_GROUPS
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      Comma-separated groups allowed to sign in. Empty allows everyone the provider lets through.
  - name: LOCALE
    group: Page
    default: "en"
    description: >-
      The language of the page.
  - name: DISABLE_SYSTEM_STATS
    group: Page
    default: "false"
    description: >-
      Set to true to hide the system stats side bar.
  - name: DISK_MOUNTS
    group: Page
    default: "/"
    description: >-
      Comma-separated mount points to show disk space for, like /,/DATA.
  - name: LIVE_UPDATES
    group: Page
    default: "true"
    description: >-
      Set to false to turn off live updates of logs and stats.
---

# Cronmaster

Cronmaster is a web page for the cron jobs on your server. It reads the host's crontabs, lets you add, edit, pause and delete jobs with a schedule helper, keeps a library of scripts, runs any job right now and keeps its logs, and shows the system's CPU, memory and disk use on the side.

## Features

- List, add, edit, pause and delete cron jobs of one or more users
- Schedule helper that explains cron times in plain words
- Script library with an editor and snippets
- Run a job now and read its logs, with live updates
- System stats: CPU, memory, disks and network
- Password and OpenID Connect sign-in, REST API

## How to use

1. Open Cronmaster from your dashboard.
2. Sign in with the password from the app's logs (box marked CREDENTIALS).
3. Click New cron job, pick a schedule and type the command.

## Before you install

Cronmaster runs **privileged, in the host's process space, as root**: it edits the crontabs of the box itself and runs jobs on it. Only install it if you want a web page with that much power, and keep it on your home network. The sign-in password is made on the first start and shown in the app's logs, in the box marked CREDENTIALS; set `AUTH_PASSWORD` to choose your own. Jobs only run if the host has a cron daemon. More settings are in the Variables tab; add them in the app settings.
