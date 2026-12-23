---
site: https://www.portainer.io
source: https://github.com/portainer/portainer
screenshots: [Home, First admin account]
keywords: [docker, containers, stacks, compose, images, management, dashboard]
services:
  - { name: Web App, path: /, icon: globe }
---

# Portainer

Portainer Community Edition is a web page for Docker. Start, stop and inspect containers, read logs, open a console, pull images, and deploy Compose stacks, without the command line.

## Features

- Containers, images, volumes and networks in one place
- Logs, stats and a console for each container
- Deploy stacks from Compose files or Git
- App templates for one-click installs
- Users and teams with rights
- Manage more Docker hosts with agents

## How to use

1. Open the Portainer log in the ZimaOS app settings and copy the setup token.
2. Open Portainer within 5 minutes, paste the token and make the admin account.
3. Pick Get Started to manage this ZimaOS.

## Before you install

Nothing needs to be set. On first start Portainer writes a setup token to its log; open the app within 5 minutes and make the admin account with it, or restart the app if it timed out. Portainer uses the Docker socket to manage your containers.
