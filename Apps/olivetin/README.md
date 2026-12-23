---
site: https://www.olivetin.app
source: https://github.com/OliveTin/OliveTin
screenshots: [Dashboard, Command output, Logs, Entities]
keywords: [shell, scripts, buttons, automation, web UI, commands, webhooks, home lab]
services:
  - { name: Web App, path: /, icon: globe }
---

# OliveTin

OliveTin gives safe and simple access to predefined shell commands from a web page. Turn a script into a button, add arguments with checks, see the output and the history, and choose who may run what.

## Features

- A button for every command in config.yaml
- Arguments with types and checks
- Output shown live, with a full history
- Users, guests and access rules
- Webhooks, schedules and actions on start
- Entity files for servers, containers and more

## How to use

1. Open OliveTin to see the example actions.
2. Edit config.yaml in /DATA/AppData/olivetin/config with the Files app.
3. Restart the app to load your own actions.

## Before you install

OliveTin starts with its example actions. Your own actions go in config.yaml in the app folder. Commands run inside the OliveTin container.
