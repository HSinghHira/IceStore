---
source: https://github.com/AnthonyGress/lab-dash
keywords: [dashboard, homelab, start page, Homarr, Homepage, widgets, Dashy, links]
variables:
  - name: SECRET
    group: Security
    default: ""
    description: >-
      The key that signs sign-ins and encrypts widget passwords.
      Made on first start when empty.
---

# Lab Dash

Lab Dash is a start page for your home server. Arrange links to your apps by dragging them, group them into pages, and add widgets for the weather, the time, system stats, disks, Pi-hole, AdGuard, qBittorrent, Sonarr, Radarr and more. The passwords and API keys of your widgets are stored encrypted.

## Features

- Drag-and-drop app links and pages
- System, disk and network stats
- Widgets for Pi-hole, AdGuard, torrents and the arr apps
- Weather, clock and search
- Encrypted widget passwords and API keys
- Themes and backgrounds

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8724.
2. Make your admin account when asked.
3. Press edit and drag in app links and widgets.

## Before you install

The secret key that protects your widget passwords is made on the first start and kept in the config folder. More settings are in the Variables tab; add them in the app settings.
