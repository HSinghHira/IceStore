---
site: https://wiki.znc.in
source: https://github.com/znc/znc
keywords: [irc, bouncer, chat, irc client, message history, Libera Chat, IRCCloud]
services:
  - { name: Web page, path: /, icon: globe }
---

# ZNC

ZNC is an IRC bouncer. It stays connected to your IRC networks all the time, so you never miss a message, and your IRC clients on the computer and the phone connect to ZNC instead and get what was said while you were away.

## Features

- Always online on your IRC networks
- Plays back the messages you missed when you reconnect
- Several users and networks
- Web admin page for users, networks and modules
- Modules for logging, away messages, SASL and more

## How to use

1. Open ZNC from your dashboard and sign in as admin with the password admin.
2. Change the password, then add your IRC network under Your Settings.
3. In your IRC client, connect to your ZimaOS address on port 7769 with user admin/network and your password.

## Before you install

The first sign-in is user **admin** with the password **admin**: change it straight away under Your Settings. Then add your IRC networks there. Your IRC client connects to `[ZIMAOS-IP-ADDRESS]` port 7769, with the server password `admin/<network>:<password>`.
