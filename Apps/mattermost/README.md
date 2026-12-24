---
site: https://mattermost.com
source: https://github.com/mattermost/mattermost
screenshots: [Channels and threads]
keywords: [team chat, messaging, channels, collaboration, calls, Slack, Microsoft Teams, Rocket.Chat]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: MM_EMAILSETTINGS_SMTPSERVER
    group: Email
    default: ""
    description: >-
      Mail server for notifications and invites.
  - name: MM_EMAILSETTINGS_SMTPPORT
    group: Email
    default: ""
    description: >-
      Port of the mail server.
  - name: MM_EMAILSETTINGS_SMTPUSERNAME
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: MM_EMAILSETTINGS_SMTPPASSWORD
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: MM_EMAILSETTINGS_FEEDBACKEMAIL
    group: Email
    default: ""
    description: >-
      Sender of Mattermost's emails.
---

# Mattermost

Mattermost is an open source team chat. Talk in channels and threads, send files, search everything, and add calls, boards and playbooks. Desktop and phone apps connect to your own server. PostgreSQL runs inside the app.

## Features

- Public and private channels, threads and direct messages
- Desktop and phone apps
- File sharing and full text search
- Calls and screen sharing with the Calls plugin
- Webhooks, bots and plugins

## How to use

1. Open Mattermost from the your dashboard.
2. Create the first account. It becomes the system admin.
3. Create a team, then invite people or connect the desktop and phone apps.

## Before you install

`MM_SERVICESETTINGS_SITEURL` must be the address you open Mattermost at, like `http://192.168.1.20:7748`. The first account becomes the system admin. Mattermost keeps its settings in its database, and files, logs and plugins in the app's data folder. Change any setting in the System Console.
