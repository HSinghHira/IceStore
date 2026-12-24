---
site: https://www.igniterealtime.org/projects/openfire/
source: https://github.com/igniterealtime/Openfire
keywords: [xmpp, jabber, chat server, instant messaging, group chat, Slack]
services:
  - { name: Admin console, path: /, icon: server }
---

# Openfire

Openfire is a real-time chat server that speaks XMPP (Jabber). Set it up in a few clicks from its web admin console, add users, and chat with apps like Spark, Gajim, Conversations or Monal.

## Features

- Web admin console with a setup wizard
- Built-in database, so nothing else to install
- Group chat rooms, file transfer and offline messages
- Plugins for web chat, monitoring and more
- Works with any XMPP client on desktop and phone

## How to use

1. Open Openfire from the your dashboard.
2. Follow the setup wizard and pick the embedded database.
3. Add users, then connect an XMPP app to port 7705.

## Before you install

The setup wizard runs on the first visit to http://[ZIMAOS-IP-ADDRESS]:7704. Pick the Embedded Database so nothing else is needed. Chat apps connect to port 7705, not the usual 5222, so set the port in your app's advanced settings. Openfire's image is for amd64 (Intel and AMD) only.
