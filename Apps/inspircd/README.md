---
site: https://www.inspircd.org
source: https://github.com/inspircd/inspircd-docker
keywords: [irc, irc server, chat, chat server, ircd, channels, UnrealIRCd]
variables:
  - name: INSP_NET_SUFFIX
    group: Server
    default: ".example.com"
    description: >-
      The ending added to the server name.
  - name: INSP_SERVER_NAME
    group: Server
    default: ""
    description: >-
      The full server name. It must look like a domain name. Left
      empty it is made from the container ID.
  - name: INSP_ADMIN_NAME
    group: Server
    default: "Adam Inistrator"
    description: >-
      The admin name the /admin command shows.
  - name: INSP_ADMIN_DESC
    group: Server
    default: "Supreme Overlord"
    description: >-
      The admin description the /admin command shows.
  - name: INSP_ADMIN_EMAIL
    group: Server
    default: ""
    description: >-
      The admin email the /admin command shows.
  - name: INSP_ENABLE_DNSBL
    group: Server
    default: "yes"
    description: >-
      Set to no to stop checking visitors against DNS block lists.
      Try this if people can't connect.
  - name: INSP_CONNECT_HASH
    group: Server
    default: ""
    description: >-
      Set to bcrypt or another hash name when
      INSP_CONNECT_PASSWORD is a hash instead of plain text.
  - name: INSP_OPER_NAME
    group: Operator
    default: "oper"
    description: >-
      The operator name for /oper.
  - name: INSP_OPER_PASSWORD_HASH
    group: Operator
    default: ""
    description: >-
      The hashed operator password. No operator exists until this
      or INSP_OPER_FINGERPRINT is set.
  - name: INSP_OPER_HASH
    group: Operator
    default: "hmac-sha256"
    description: >-
      The hash type of the operator password.
  - name: INSP_OPER_HOST
    group: Operator
    default: "*@*"
    description: >-
      The hosts allowed to become operator.
  - name: INSP_OPER_SSLONLY
    group: Operator
    default: "yes"
    description: >-
      Set to no to allow /oper without TLS.
  - name: INSP_OPER_FINGERPRINT
    group: Operator
    default: ""
    description: >-
      The SHA256 fingerprint of a TLS client certificate that may
      become operator.
---

# InspIRCd

InspIRCd is a long-standing IRC server. Run it on your ZimaOS box and you have your own chat network: make channels, invite friends and chat with any IRC app, like HexChat, The Lounge, Halloy or mIRC.

## Features

- Channels, private messages and nick names like any IRC network
- Plain and TLS client ports
- Optional server password so only people you tell can join
- Optional operator account for admin commands
- Can link to other IRC servers

## How to use

1. Open your IRC app, like HexChat, Halloy or The Lounge.
2. Add a server with the address [ZIMAOS-IP-ADDRESS] and port 8567.
3. Connect, then type /join

## Before you install

InspIRCd has no web page. Connect with an IRC app to [ZIMAOS-IP-ADDRESS] on port 8567, or 8568 for TLS. Anyone who can reach the port can join. Set INSP_CONNECT_PASSWORD to ask for a password. No operator account is made until you set INSP_OPER_PASSWORD_HASH, which keeps the server safe. More settings are in the Variables tab; add them in the app settings.
