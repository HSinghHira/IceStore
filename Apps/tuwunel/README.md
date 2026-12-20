---
source: https://github.com/matrix-construct/tuwunel
keywords: [matrix, chat, messaging, homeserver, federated, Synapse, Conduit]
services:
  - { name: Matrix API, path: /_matrix/client/versions, icon: server }
variables:
  - name: TUWUNEL_REGISTRATION_TOKEN
    group: Sign-up
    default: ""
    description: >-
      The token people need to sign up. Empty makes one for
      you (shown in the logs).
  - name: TUWUNEL_ALLOW_REGISTRATION
    group: Sign-up
    default: "true"
    description: >-
      false turns sign-up off completely (after your accounts
      exist).
  - name: TUWUNEL_ALLOW_FEDERATION
    group: Federation
    default: "true"
    description: >-
      false keeps your server to itself: no rooms with other
      Matrix servers.
  - name: TUWUNEL_TRUSTED_SERVERS
    group: Federation
    default: ""
    description: >-
      Servers to ask for other servers' keys, as a list like
      ["matrix.org"] (the default).
  - name: TUWUNEL_MAX_REQUEST_SIZE
    group: Media
    default: "20000000"
    description: >-
      Largest upload in bytes (about 20 MB).
  - name: TUWUNEL_ALLOW_ENCRYPTION
    group: Rooms
    default: "true"
    description: >-
      false stops new rooms from turning on end-to-end
      encryption.
  - name: TUWUNEL_NEW_USER_DISPLAYNAME_SUFFIX
    group: Sign-up
    default: ""
    description: >-
      Text added after new users' display names (upstream adds
      a flag emoji when unset).
  - name: TUWUNEL_LOG
    group: Advanced
    default: "info"
    description: >-
      Log level: error, warn, info, debug.
---

# Tuwunel

Tuwunel is a fast, lightweight homeserver for Matrix, the open and federated chat network, and the successor to conduwuit. Run your own chat server for family, friends or a team, use any Matrix app (Element, FluffyChat, Cinny, Element X), and talk to people on other Matrix servers if you want. This app turns on sign-up with a registration token made for each install.

## Features

- A full Matrix homeserver in one small program
- Works with Element, FluffyChat, Cinny and other Matrix apps
- End-to-end encrypted rooms and direct messages
- Federation with the rest of the Matrix network (with a domain)
- Sign-up protected by a registration token
- Admin commands in a chat room

## How to use

1. Set TUWUNEL_SERVER_NAME before you install.
2. Open the app's logs and copy the registration token from the box marked CREDENTIALS.
3. In a Matrix app, sign up on homeserver http://[ZIMAOS-IP-ADDRESS]:7192 with the token. The first account is the admin.

## Before you install

Set TUWUNEL_SERVER_NAME before you install: it is part of every user ID and can never change. Without a domain, use your ZimaOS IP and port; that works at home but not with other Matrix servers.

Talking to other Matrix servers (federation) and Element on the web need https with your domain: point a reverse proxy at port 7192 and use that domain as the server name.
