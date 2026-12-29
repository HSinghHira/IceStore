---
site: https://pelican.dev
source: https://github.com/pelican-dev/panel
screenshots: [Modpack browser, Plugins, Server status]
keywords: [game server, panel, Minecraft, hosting, Pterodactyl, server manager]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: MAIL_DRIVER
    group: Email
    default: "log"
    description: >-
      How the panel sends email. Use smtp to send real mail.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server.
  - name: MAIL_PORT
    group: Email
    default: ""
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
  - name: MAIL_FROM
    group: Email
    default: ""
    description: >-
      Address the mail comes from.
  - name: MAIL_SCHEME
    group: Email
    default: ""
    description: >-
      smtps for TLS from the start, or blank.
  - name: TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Addresses of reverse proxies in front of the panel, comma separated.
  - name: APP_DEBUG
    group: Server
    default: "false"
    description: >-
      Set to true to show errors while you troubleshoot.
---

# Pelican Panel

Pelican Panel is a web panel for game servers. You add one or more machines running Pelican's Wings agent, then create, start, stop and update servers for Minecraft and many other games from one page, with a console, file manager, backups and sub-users.

## Features

- Create and control game servers from the browser
- Live console, file manager and scheduled tasks
- Ready-made eggs for Minecraft and many other games
- Users, sub-users and permissions
- Plugins and themes

## How to use

1. Set APP_URL to your ZimaOS address before you install.
2. Open the panel and finish the installer to make your admin account.
3. Add a node and install Wings on the machine that will run the game servers.

## Before you install

**You must set `APP_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7785`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7785`. Then open that address with `/installer` at the end to make your admin account. Game servers run on machines with Pelican's Wings agent, which you add as nodes afterwards.
