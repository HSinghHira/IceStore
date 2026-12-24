---
site: https://craftycontrol.com
source: https://gitlab.com/crafty-controller/crafty-4
keywords: [minecraft, game server, bedrock, panel, paper, forge, Pterodactyl, MCSManager]
services:
  - { name: Web panel, path: /, icon: server }
---

# Crafty Controller

Crafty Controller runs your Minecraft servers from a web page. Make Java (Vanilla, Paper, Fabric, Forge and more) or Bedrock servers in a few clicks, start and stop them, type in the live console, edit files, schedule restarts and backups, and give friends their own logins with only the rights you choose. Crafty makes its own admin password on the first start.

## Features

- Create Java and Bedrock servers from server jars in a few clicks
- Live console, player list and stats
- File manager and server.properties editor
- Scheduled tasks, restarts and backups
- Users and roles with per-server rights
- Import existing servers
- Webhooks for Discord and more

## How to use

1. Open Crafty at https://[ZIMAOS-IP-ADDRESS]:7955 and accept the browser warning (Crafty makes its own certificate).
2. Sign in as admin with the password from default-creds.txt, then change it.
3. Create a server and give it port 25565, 25566 or 25567.

## Before you install

Crafty's web panel is **https only, with its own certificate**: open `https://[ZIMAOS-IP-ADDRESS]:7955` and accept the browser warning. The **admin password** is made on the first start and written to `/DATA/AppData/crafty/config/default-creds.txt` (open it in the Files app; user `admin`). Three Java servers and one Bedrock server can be reached from outside: in Crafty give them ports 25565, 25566, 25567 (Java) or 19132 (Bedrock), and players connect to your ZimaOS IP on 7956, 7957, 7958 or UDP 7959.
