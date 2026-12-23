---
site: https://playit.gg
source: https://github.com/WisdomSky/playit-docker-web
screenshots: [Setup page, Agent wizard]
keywords: [tunnel, playit, port forwarding, minecraft, game server, cgnat, ngrok]
services:
  - { name: Web App, path: /, icon: globe }
---

# Playit Docker Web

Playit Docker Web runs the playit.gg agent with a simple setup page. Link it to your free playit.gg account, and friends can reach your game servers and apps through a playit tunnel, with no port forwarding on your router.

## Features

- A setup page that links the agent to your playit.gg account
- Tunnels for Minecraft, Terraria and other game servers
- Works behind CGNAT and strict routers
- Runs on the host network so it reaches every local app
- Keeps the agent key in the config folder

## How to use

1. Open Playit Docker Web from the ZimaOS dashboard.
2. Click Start Setup and follow the playit.gg wizard.
3. Make tunnels on playit.gg that point at your local apps.

## Before you install

Nothing needs to be set. It runs on the host network so tunnels reach your local apps. You need a free playit.gg account. The setup page has no sign-in; keep it on your home network.
