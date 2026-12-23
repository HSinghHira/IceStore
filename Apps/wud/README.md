---
site: https://getwud.github.io/wud/
source: https://github.com/getwud/wud
screenshots: [Containers with updates]
keywords: [docker, updates, containers, image updates, notifications, watchtower, Diun]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: WUD_WATCHER_LOCAL_CRON
    group: Watcher
    default: "0 * * * *"
    description: >-
      When to check for updates, as a cron line. The default is every
      hour.
  - name: WUD_WATCHER_LOCAL_WATCHBYDEFAULT
    group: Watcher
    default: "true"
    description: >-
      false only watches containers with the wud.watch=true label.
  - name: WUD_AUTH_SESSION_SECRET
    group: Security
    default: ""
    description: >-
      32 or more random characters, so sign-ins survive a new container.
  - name: WUD_TRIGGER_NTFY_LOCAL_TOPIC
    group: Notifications
    default: ""
    description: >-
      An ntfy topic to send update news to. See the WUD docs for every
      trigger.
  - name: WUD_TRIGGER_TELEGRAM_LOCAL_BOTTOKEN
    group: Notifications
    default: ""
    description: >-
      A Telegram bot token for update news.
  - name: WUD_TRIGGER_TELEGRAM_LOCAL_CHATID
    group: Notifications
    default: ""
    description: >-
      The Telegram chat that gets the news.
  - name: WUD_SERVER_PORT
    group: Server
    default: "3000"
    description: >-
      The port inside the container. Leave it.
---

# WUD

WUD (What's Up Docker) watches your running containers and checks their registries for newer image versions. It shows what can be updated and can tell you through many notification services.

## Features

- Finds newer tags for every running container
- Works with Docker Hub, GHCR, GitLab, Quay and more
- Notifications by email, Telegram, ntfy, Discord, MQTT and many others
- Rules per container with labels
- Users with roles and API tokens

## How to use

1. Open WUD from the your dashboard.
2. Sign in with the admin user name and the password you typed.
3. See which containers have updates.

## Before you install

Type an admin password in `WUD_AUTH_ADMIN_PASSWORD` first; WUD refuses to start without an admin. It reads the Docker socket (read only) to list your containers.
