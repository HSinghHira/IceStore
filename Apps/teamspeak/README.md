---
site: https://www.teamspeak.com
source: https://github.com/TeamSpeak-Systems/teamspeak-linux-docker-images
keywords: [voice chat, gaming, voip, teamspeak, ts3, Discord, Mumble, Ventrilo]
variables:
  - name: TS3SERVER_QUERY_PROTOCOLS
    group: ServerQuery
    default: "raw"
    description: >-
      ServerQuery protocols: raw on port 10011, ssh on port 10022,
      both, or empty to turn it off.
  - name: TS3SERVER_IP_WHITELIST
    group: ServerQuery
    default: "query_ip_whitelist.txt"
    description: >-
      The file of addresses that are never flood-limited on
      ServerQuery.
  - name: TS3SERVER_IP_BLACKLIST
    group: ServerQuery
    default: "query_ip_blacklist.txt"
    description: >-
      The file of addresses blocked from ServerQuery.
  - name: TS3SERVER_DB_CLIENTKEEPDAYS
    group: Server
    default: "30"
    description: >-
      Days a client who never comes back is kept in the database.
  - name: TS3SERVER_LOG_QUERY_COMMANDS
    group: Logs
    default: "0"
    description: >-
      Set to 1 to log every ServerQuery command.
---

# TeamSpeak 3 Server

TeamSpeak 3 Server is the voice chat server that gaming groups have used for years. Run your own on your ZimaOS box: make channels, give people roles and talk with clear, low-delay voice from the TeamSpeak app on Windows, Mac, Linux, Android or iPhone.

## Features

- Clear, low-delay voice chat in channels
- Server groups, channel groups and permissions
- File sharing in channels and custom avatars
- ServerQuery for bots and admin tools
- Free license for up to 32 people at once

## How to use

1. Open the app's logs and copy the token marked token= in the box about the ServerAdmin privilege key.
2. Open the TeamSpeak app and connect to [ZIMAOS-IP-ADDRESS]:8572.
3. Paste the privilege key when it asks, so you become the server admin.
4. Make channels and invite your friends.

## Before you install

Installing means you accept the TeamSpeak license, which allows up to 32 people at once for free. Read it at https://www.teamspeak.com/en/features/licensing/ On the first start the logs show the ServerQuery admin password and a privilege key token. Copy both, because they are only shown once. TeamSpeak has no web page. Connect with the TeamSpeak app to [ZIMAOS-IP-ADDRESS]:8572. TeamSpeak only runs on Intel and AMD (amd64) machines. More settings are in the Variables tab; add them in the app settings.
