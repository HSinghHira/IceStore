---
site: https://www.pufferpanel.com
source: https://github.com/pufferpanel/pufferpanel
keywords: [game server, minecraft, game panel, terraria, valheim, server manager, Pterodactyl, AMP]
services:
  - { name: Web page, path: /, icon: globe }
---

# PufferPanel

PufferPanel is a game server panel. Make Minecraft, Terraria, Valheim, Factorio and many other servers from ready templates, then start, stop, watch the console and edit files from your browser.

## Features

- Ready templates for many games
- Console, files and settings in the browser
- Users and permissions per server
- SFTP access to server files
- Server stats and scheduled tasks

## How to use

1. Open PufferPanel from the your dashboard.
2. Sign in with the email and password from the app's logs.
3. Add a server from a template and set its port to 7723, 7724, 7725 or 7726.

## Before you install

Set `PUFFERPANEL_ADMIN_EMAIL` to your email; leave `PUFFERPANEL_ADMIN_PASSWORD` empty and a random password is made and shown in the app's logs, in the box marked CREDENTIALS. The account is made on the first start only; change the password in PufferPanel later. Four game ports are published, 7723 to 7726: give each game server one of them so players can connect. Server files can also be reached by SFTP on port 7722.
