---
source: https://github.com/balzack/databag
keywords: [messenger, chat, messaging, private chat, WhatsApp, Signal]
screenshots: [A topic in the web app]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN
    group: Admin
    default: "(made for you)"
    description: >-
      Admin password. Blank means one is made and printed in
      the log. No single quotes.
---

# Databag

Databag is a small, federated messenger for your family and friends. Messages are organized in topics, can be end-to-end encrypted (sealed), and support photos, video, audio and files. Identity is a key pair, so accounts on different Databag servers can talk to each other. There are apps for Android and iOS, plus the web app.

## Features

- Topic-based chats with photos, video and files
- End-to-end encrypted sealed topics
- Federated between Databag servers
- Android, iOS and web apps
- Audio and video calls with a relay server
- Light enough for a Raspberry Pi

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7230/#/admin and sign in with the admin password from the app log.
2. Make an account link or turn on open sign-up.
3. Make your account, then add contacts and start a topic.

## Before you install

The phone apps and other Databag servers need HTTPS. For those, put Databag behind a reverse proxy with your domain.
