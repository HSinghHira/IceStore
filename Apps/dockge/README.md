---
site: https://dockge.kuma.pet
source: https://github.com/louislam/dockge
screenshots: [Stack editor]
keywords: [docker, compose, stacks, containers, docker management, Portainer]
variables:
  - name: DOCKGE_ENABLE_CONSOLE
    group: Features
    default: "false"
    description: >-
      Set to true to turn on the console that runs commands inside the Dockge container itself.
---

# Dockge

Dockge is a simple, fast web page for Docker compose stacks, from the maker of Uptime Kuma. Write or paste a compose file, press Deploy and watch it start, with the files kept as plain folders on your disk.

## Features

- Create, edit, start, stop, restart and delete compose stacks
- Interactive compose editor and a web terminal
- Live progress while images pull and containers start
- Turns a `docker run` command into a compose file
- Stacks stay as plain `compose.yaml` files you can edit anywhere
- Manage other Docker hosts with Dockge agents

## How to use

1. Open Dockge and create your admin account.
2. Click "Compose", paste or write a compose file and give the stack a name.
3. Click "Deploy" and watch it start.

## Before you install

Dockge talks to Docker through its socket, so it can start, stop and delete any container on your server; only share the login with people you trust. There is no default login: the first page asks you to create the admin account. Stacks are kept in `/DATA/AppData/dockge/stacks`, one folder each, at the same path inside the app as on the server so relative paths in your compose files work. Leave `DOCKGE_STACKS_DIR` as it is. Stacks you make in Dockge are ordinary Docker compose projects and don't appear as ZimaOS apps. The app is ready about 10 seconds after it starts.
