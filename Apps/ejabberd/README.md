---
site: https://www.ejabberd.im
source: https://github.com/processone/ejabberd
keywords: [xmpp, jabber, chat server, messaging, mqtt, group chat, Prosody, Openfire]
services:
  - { name: Web page, path: /admin/, icon: globe }
---

# ejabberd

ejabberd is a mature XMPP server used by large chat services and small teams alike. Run your own chat server, then connect any XMPP app such as Conversations, Gajim, Monal or Dino for private chats, group rooms and file sharing.

## Features

- One-to-one chats, group rooms and contact lists
- Works with any XMPP app on phone and desktop
- Web admin page to add users and rooms
- MQTT broker and REST API built in
- Stores everything in its own built-in database

## How to use

1. Open ejabberd from the your dashboard and sign in as admin@ followed by your ZimaOS IP, with the admin password from the app settings.
2. Add users under Virtual Hosts, your ZimaOS IP, Users.
3. In an XMPP app, sign in as user@your ZimaOS IP, with the server set to your ZimaOS IP and port 7731.

## Before you install

`EJABBERD_MACRO_HOST` is the chat domain: accounts are named user@that-name, so set it before the first start (your ZimaOS IP works on your home network). The admin account, admin@ that name, is made on the first start with `REGISTER_ADMIN_PASSWORD`. Chat apps connect on port 7731 and the certificate is self-signed, so allow it in the app.
