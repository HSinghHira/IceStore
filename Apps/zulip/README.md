---
site: https://zulip.com/
source: https://github.com/zulip/zulip
screenshots: [Chat]
keywords: [team chat, chat, messaging, topics, threads, Slack, Mattermost, Rocket.Chat, Discord]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SETTING_EMAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for sign-up confirmations, invites and notifications.
  - name: SETTING_EMAIL_HOST_USER
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SECRETS_email_password
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SETTING_EMAIL_PORT
    group: Email
    default: "587"
    description: >-
      SMTP port.
  - name: SETTING_EMAIL_USE_TLS
    group: Email
    default: "True"
    description: >-
      True to use STARTTLS.
  - name: SETTING_NOREPLY_EMAIL_ADDRESS
    group: Email
    default: ""
    description: >-
      Address Zulip sends its emails from.
  - name: SETTING_FAKE_EMAIL_DOMAIN
    group: Advanced
    default: "zulip.home.arpa"
    description: >-
      Domain for bot addresses; needed because the server's address is an IP.
  - name: ZULIP_AUTH_BACKENDS
    group: Accounts
    default: "EmailAuthBackend"
    description: >-
      Sign-in methods, comma separated (for example EmailAuthBackend,GitHubAuthBackend).
  - name: AUTO_BACKUP_ENABLED
    group: Backups
    default: "True"
    description: >-
      True makes a database backup in the backups folder every day.
  - name: AUTO_BACKUP_INTERVAL
    group: Backups
    default: "30 3 * * *"
    description: >-
      When the daily backup runs, in cron format.
---

# Zulip

Zulip is open source team chat built around topics. Every message in a channel belongs to a short topic, like an email subject, so you can catch up on what matters, answer an old thread without derailing a new one, and read in any order. It has direct messages, search, mentions, emoji reactions, file uploads, code blocks and math, plus hundreds of integrations and bots. PostgreSQL, RabbitMQ, Redis and memcached run inside the app.

## Features

- Channels with topics, so conversations stay apart
- Direct and group messages, mentions and reactions
- Fast full-text search and an inbox view
- File uploads, code blocks, math and polls
- User groups, roles and invite links
- Integrations, bots and a REST API

## How to use

1. Set PUBLIC_URL to the address you open Zulip at, like http://[ZIMAOS-IP-ADDRESS]:7535, before you install.
2. After the first start (several minutes), open the app's log and copy the CREATE YOUR ORGANIZATION link from the CREDENTIALS box.
3. Open that link, name your organization and make your owner account, then invite people with an invite link under the gear menu.

## Before you install

Set `PUBLIC_URL` to the address you open Zulip at, like `http://[ZIMAOS-IP-ADDRESS]:7535`, with your ZimaOS address in it: Zulip only answers on that address. The first start takes several minutes, and Zulip needs about 4 GB of memory. Zulip has no default account: open the link in the CREDENTIALS box in the app's log to create your organization and your owner account. Over plain http the web app works on your network; the mobile apps need https, so put a reverse proxy with your domain in front and set `PUBLIC_URL` to that `https://` address. Email is optional; without it, invite people with invite links.
