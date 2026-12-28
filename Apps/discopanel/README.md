---
site: https://discopanel.app/
source: https://github.com/discohaus/discopanel
screenshots: [Dashboard, Server console, Modpacks, Proxy settings]
keywords: [minecraft, game server, server panel, modpacks, curseforge, modrinth, Pterodactyl]
variables:
  - name: DISCOPANEL_SERVER_PORT
    group: Server
    default: "8080"
    description: >-
      The web port inside the container.
  - name: DISCOPANEL_LOGGING_LEVEL
    group: Server
    default: "info"
    description: >-
      debug, info, warn or error.
---

# DiscoPanel

DiscoPanel is a web panel for Minecraft servers. Pick a Minecraft version or a modpack from CurseForge or Modrinth and it makes the server for you, with the right Java, as its own container. You get a live console, file editor, backups, user accounts and a proxy that sends players to the right server by host name.

## Features

- Any Minecraft version, Paper, Forge, Fabric and more
- CurseForge and Modrinth modpacks
- Live console, RCON and log streaming
- Hostname proxy for many servers on one port
- Users, roles and a recovery key

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8364 and make the admin account.
2. Save the recovery key it shows.
3. Click Create Server, pick a version or modpack and start it.
4. Players join on the port the server page shows.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8364 right after installing. The first person to open it makes the admin account. DiscoPanel uses Docker on your box to start Minecraft servers, so each server shows as its own container.
