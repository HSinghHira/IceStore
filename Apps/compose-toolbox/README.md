---
site: https://github.com/bluegoosemedia/composetoolbox
source: https://github.com/bluegoosemedia/composetoolbox
screenshots: [Editor, Dark mode]
keywords: [docker compose, yaml, validator, linter, editor, compose file, devops]
services:
  - { name: Editor, path: /, icon: code }
---

# Compose Toolbox

Compose Toolbox is a web editor for docker-compose.yml files. Paste or write a compose file and it checks it as you type, suggests fixes and best practices, and shows what it does in a plain overview of services, ports, volumes and networks.

## Features

- Code editor with YAML highlighting
- Checks the compose file as you type
- Suggestions for fixes and best practices
- Overview of services, ports, environment, volumes and networks
- Quick insert templates, plus your own
- Light and dark mode

## How to use

1. Open Compose Toolbox from your dashboard.
2. Paste a docker-compose.yml into the editor on the left.
3. Read the checks, suggestions and overview on the right, then copy the fixed file.

## Before you install

Compose Toolbox needs no setup and has no sign-in. Open `http://[ZIMAOS-IP-ADDRESS]:7561` and paste a compose file. On first start it puts two files in `/DATA/AppData/compose-toolbox/data`: `startup/startup-template.yml`, the file the editor opens with, and `custom-templates/custom-templates.yml`, your own quick insert snippets. Upstream only publishes a `latest` image, so updates come when you reinstall or pull the app again.
