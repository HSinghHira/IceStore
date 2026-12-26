---
site: https://pterodactyl.io/
source: https://github.com/pterodactyl/panel
screenshots: [Admin area: servers (v2 announcement)]
keywords: [game server, game panel, Minecraft, Rust, Valheim, Wings, server management, Multicraft, AMP]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: APP_NAME
    group: General
    default: "Pterodactyl"
    description: >-
      The name shown in the panel and in emails.
  - name: APP_TIMEZONE
    group: General
    default: "UTC"
    description: >-
      The panel's time zone.
  - name: APP_LOCALE
    group: General
    default: "en"
    description: >-
      The panel's default language.
  - name: APP_ENVIRONMENT_ONLY
    group: General
    default: "true"
    description: >-
      Set to false to let the admin area's Settings page change settings (kept in the database).
  - name: RECAPTCHA_ENABLED
    group: Security
    default: "true"
    description: >-
      Shows Google reCAPTCHA on the sign-in page. It needs internet access in the browser; set to false on an offline network.
  - name: RECAPTCHA_WEBSITE_KEY
    group: Security
    default: ""
    description: >-
      Your own reCAPTCHA site key.
  - name: RECAPTCHA_SECRET_KEY
    group: Security
    default: ""
    description: >-
      Your own reCAPTCHA secret key.
  - name: TRUSTED_PROXIES
    group: Security
    default: ""
    description: >-
      Comma-separated IPs of a reverse proxy in front of the panel, or * for any.
  - name: MAIL_MAILER
    group: Email
    default: "smtp"
    description: >-
      How to send email: smtp, or log to only write emails to the log.
  - name: MAIL_HOST
    group: Email
    default: "smtp.example.com"
    description: >-
      SMTP server.
  - name: MAIL_PORT
    group: Email
    default: "25"
    description: >-
      SMTP port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: MAIL_ENCRYPTION
    group: Email
    default: "tls"
    description: >-
      tls, ssl or leave it out.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: "no-reply@example.com"
    description: >-
      The sender of emails.
  - name: MAIL_FROM_NAME
    group: Email
    default: "Pterodactyl Panel"
    description: >-
      The sender's name.
  - name: PTERODACTYL_CLIENT_DATABASES_ENABLED
    group: Servers
    default: "true"
    description: >-
      Lets users make databases for their servers.
  - name: PTERODACTYL_CLIENT_ALLOCATIONS_ENABLED
    group: Servers
    default: "false"
    description: >-
      Lets users add ports to their servers themselves.
  - name: PTERODACTYL_CLIENT_ALLOCATIONS_RANGE_START
    group: Servers
    default: ""
    description: >-
      First port users may add.
  - name: PTERODACTYL_CLIENT_ALLOCATIONS_RANGE_END
    group: Servers
    default: ""
    description: >-
      Last port users may add.
  - name: PTERODACTYL_SEND_INSTALL_NOTIFICATION
    group: Servers
    default: "true"
    description: >-
      Emails the owner when a server finishes installing.
  - name: PTERODACTYL_EXTENSIONS_ENABLED
    group: Servers
    default: ""
    description: >-
      Set to true to turn on panel extensions.
  - name: PTERODACTYL_TELEMETRY_ENABLED
    group: Server
    default: "true"
    description: >-
      Set to false to stop sending anonymous usage data to Pterodactyl.
  - name: APP_ACTIVITY_PRUNE_DAYS
    group: Server
    default: "90"
    description: >-
      Days to keep activity logs.
  - name: QUEUE_WORKER_ENABLED
    group: Server
    default: "true"
    description: >-
      Runs the background job worker. Leave it on.
  - name: SCHEDULER_ENABLED
    group: Server
    default: "true"
    description: >-
      Runs the task scheduler (server schedules). Leave it on.
  - name: LOG_LEVEL
    group: Server
    default: "debug"
    description: >-
      How much the panel writes to its log.
---

# Pterodactyl

Pterodactyl is a control panel for game servers. You add one or more machines running its Wings agent, and the panel starts, stops and watches every game server on them, each in its own Docker container. Players and friends get their own accounts with a live console, a file manager, schedules, backups, databases and sub-users. Eggs (ready-made templates) cover Minecraft, Rust, Terraria, Valheim, ARK, Source games, Discord bots and many more. This app is the panel, with MariaDB and Redis inside; the game servers run on Wings.

## Features

- Live console, resource graphs and power buttons for every server
- File manager, SFTP, backups and scheduled tasks
- Eggs for Minecraft, Rust, Valheim, Terraria, Source games and more
- Users, sub-users and per-server permissions
- Many nodes, locations and port allocations from one panel
- Two-factor sign-in, API keys and an application API

## How to use

1. Open Pterodactyl and sign in with the username and password from the CREDENTIALS box in the app's log.
2. Open the admin area (the shield icon, or /panel), then add a Location and a Node for the machine that will run Wings.
3. Install Wings on that machine with the configuration the node page gives you, then create a server from an Egg.

## Before you install

Pterodactyl needs your ZimaOS address: set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7489` with your IP, because Wings nodes use it to reach the panel. The admin username and password are in the CREDENTIALS box in the app's log. This app is the panel only: the game servers themselves run on Wings, a separate agent with Docker, on this or another machine. Emails fail until you set the email variables. MariaDB and Redis run inside the app and keep everything in the data folder.
