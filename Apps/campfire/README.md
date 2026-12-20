---
source: https://github.com/basecamp/once-campfire
keywords: [chat, group chat, messaging, team chat, rooms, Slack]
screenshots: [Chat room, Rooms, Dark mode]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: BASE_URL
    group: Address
    default: ""
    description: >-
      Your public address, like https://chat.example.com. Used for
      links in emails.
  - name: TLS_DOMAIN
    group: Address
    default: ""
    description: >-
      Only when Campfire itself should get a Let's Encrypt
      certificate for this domain (it needs ports 80 and 443).
  - name: SMTP_ADDRESS
    group: Email
    default: ""
    description: >-
      Your email server, so people can reset their own passwords.
      Also set MAILER_FROM_ADDRESS and BASE_URL.
  - name: MAILER_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Who emails come from, like Campfire <campfire@example.com>.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Your email server port.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Login for your email server.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Password for your email server.
  - name: SMTP_TLS
    group: Email
    default: ""
    description: >-
      true for servers that only accept TLS from the start
      (usually port 465).
  - name: MAX_ATTACHMENT_SIZE
    group: Limits
    default: ""
    description: >-
      The largest file anyone can attach, like 25MB. Empty means
      no limit.
  - name: SKIP_TELEMETRY
    group: Other
    default: ""
    description: >-
      true turns off error reporting to Sentry.
  - name: RAILS_LOG_LEVEL
    group: Other
    default: "info"
    description: >-
      debug, info, warn or error.
  - name: WEB_CONCURRENCY
    group: Performance
    default: ""
    description: >-
      How many web processes run. Empty fits your CPUs.
---

# Campfire

Campfire is a simple web-based group chat by 37signals (the makers of Basecamp), released as open source. Make rooms for topics or teams, send direct messages, share files and get notifications, all on your own server.

## Features

- Rooms with access controls, and direct messages
- File attachments with previews
- Search, mentions and reactions
- Push notifications in the browser and on phones
- Bots through an API
- Installs as an app on phones and computers

## How to use

1. Open Campfire from the ZimaOS dashboard and follow the setup to make the admin account.
2. Make your rooms.
3. Invite people with the join link from the account menu.

## Before you install

- **Make the admin right away**: the first visitor gets the setup page. The admin's email is shown on the sign-in page as the contact.
- **HTTPS** is needed for push notifications and installing Campfire as an app. Put a reverse proxy in front of port 7134 and set `BASE_URL` to that address.
- Campfire runs over plain http inside (`DISABLE_SSL=true`). Only set `TLS_DOMAIN` if ports 80 and 443 of the domain reach this container directly.
- The IceStore image is upstream's image plus a start script that makes `SECRET_KEY_BASE` and the push keys for this install (upstream needs them set by hand). They are in `storage/.icestore-secrets`.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

Campfire is at http://[ZIMAOS-IP-ADDRESS]:7134.
