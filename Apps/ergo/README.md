---
site: https://ergo.chat
source: https://github.com/ergochat/ergo
keywords: [IRC, chat, server, ircd, NickServ, bouncer, IRCv3, messaging]
services:
  - { name: IRC, path: /, icon: server }
---

# Ergo

Ergo is a modern IRC server written in Go. It has user accounts and nickname protection (NickServ and ChanServ) built in, keeps chat history, and can act as a bouncer so you stay connected from several devices. Point any IRC client, like HexChat, Halloy, The Lounge, Weechat or Textual, at it.

## Features

- Accounts and nickname protection built in, no separate services needed
- Chat history and always-on clients (bouncer mode)
- TLS with a self-signed certificate made on the first start
- Modern IRCv3 support
- One settings file, ircd.yaml

## How to use

1. Open the app logs on the first start and note the line "Oper username:password is admin:...".
2. In your IRC client, add the server [ZIMAOS-IP-ADDRESS] on port 7927 (or 7928 with TLS, allowing the self-signed certificate).
3. Register your nickname with /msg NickServ register <password>.
4. To get admin rights, type /oper admin <the password from the logs>.

## Before you install

Ergo has no web page: it is an IRC server for IRC clients at `[ZIMAOS-IP-ADDRESS]`, port 7927 (plain) or 7928 (TLS with a self-signed certificate). The first start writes `ircd.yaml` and shows the admin (oper) password once in the app logs, in the line `Oper username:password is admin:...`; note it down. To make a new one later, run `ergo genpasswd` and put the hash under `opers` in `ircd.yaml`. The default server name is `ergo.test`; change `server.name` and `network.name` in `ircd.yaml` to your own.
