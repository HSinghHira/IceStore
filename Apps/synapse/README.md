---
source: https://github.com/element-hq/synapse
keywords: [matrix, chat, messaging, homeserver, federated, Element]
services:
  - { name: Matrix API, path: /_matrix/client/versions, icon: server }
variables:
  - name: SYNAPSE_ADMIN_USER
    group: Admin
    default: "admin"
    description: >-
      Name of the admin account made on the first start.
  - name: SYNAPSE_ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Password for that account. Empty makes one for you
      (shown in the logs).
  - name: SYNAPSE_REPORT_STATS
    group: Privacy
    default: "no"
    description: >-
      yes sends anonymous usage numbers to the Matrix team.
      Only read on the first start.
---

# Synapse

Synapse is the reference homeserver for Matrix, the open and federated chat network, made by Element. Run your own chat server for family, friends or a team, use any Matrix app (Element, FluffyChat, Cinny, Element X), and talk to people on other Matrix servers if you want. This app writes Synapse's config on the first start and makes an admin account with a password made for your install.

## Features

- The most complete Matrix homeserver
- Works with Element, FluffyChat, Cinny and other Matrix apps
- End-to-end encrypted rooms and direct messages
- Federation with the rest of the Matrix network (with a domain)
- An admin account made on the first start
- Full admin API and a homeserver.yaml you can edit

## How to use

1. Set SYNAPSE_SERVER_NAME before you install.
2. Open the app's logs and copy the admin user and password from the box marked CREDENTIALS.
3. In a Matrix app, sign in on homeserver http://[ZIMAOS-IP-ADDRESS]:7194 with that account.

## Before you install

Set SYNAPSE_SERVER_NAME before you install: it is part of every user ID and can never change. Without a domain, use your ZimaOS IP and port; that works at home but not with other Matrix servers.

Sign-up is off. Add more people with the admin API, or turn on enable_registration in /DATA/AppData/synapse/data/homeserver.yaml.

Talking to other Matrix servers (federation) and Element on the web need https with your domain: point a reverse proxy at port 7194 and use that domain as the server name.
