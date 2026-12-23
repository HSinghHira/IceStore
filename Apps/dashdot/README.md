---
site: https://github.com/MauriceNino/dashdot
source: https://github.com/MauriceNino/dashdot
screenshots: [Dark theme, Light theme]
keywords: [dashboard, server monitor, system stats, cpu, ram, storage, network, widgets]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DASHDOT_CONFIG
    group: Config
    default: ""
    description: >-
      Part or all of the config as YAML, like {cpu: {temps: {enabled:
      true}}}. It wins over dashdot.yaml and is not written to it.
  - name: DASHDOT_CONFIG_FILE
    group: Config
    default: "/app/config/dashdot.yaml"
    description: >-
      Where the config file is, inside the container.
---

# Dashdot

Dashdot is a simple, good-looking server dashboard. It shows your CPU, memory, storage, network and GPU with live graphs, and works great as a page on a wall screen or in other dashboards.

## Features

- Live graphs for CPU, RAM, storage and network
- Speed test results shown on the network card
- Dark and light themes with glass-style cards
- Widgets you can embed in other dashboards
- Every option in one YAML file or one variable

## How to use

1. Open Dashdot from the your dashboard.
2. Watch your server live.
3. Change what it shows in dashdot.yaml in the config folder, then restart the app.

## Before you install

Nothing needs to be set. Dashdot runs with `privileged: true` and `pid: host`, as upstream asks, so it can read the host hardware. It has no sign-in; keep it on your home network. Options live in `dashdot.yaml` in the config folder.
