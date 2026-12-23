---
site: https://sikamikanikobg.github.io/homelab-monitor/
source: https://github.com/SikamikanikoBG/homelab-monitor
screenshots: [Overview, Containers, GPUs]
keywords: [monitoring, gpu, homelab, docker, ollama, power, dashboard, Netdata]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SAMPLE_INTERVAL
    group: History
    default: "10"
    description: >-
      Seconds between saved samples.
  - name: RETENTION_DAYS
    group: History
    default: "180"
    description: >-
      How long history is kept.
  - name: ENABLE_CONTROLS
    group: Access
    default: "1"
    description: >-
      0 removes the start, stop and restart buttons.
  - name: ALLOW_SELF_UPDATE
    group: Access
    default: "1"
    description: >-
      0 turns off updating from the page.
  - name: AGENT_ENABLED
    group: AI
    default: "1"
    description: >-
      0 hides the AI agent completely.
  - name: CHECK_UPDATES
    group: Updates
    default: "true"
    description: >-
      false stops the daily check for new versions.
  - name: PUBLIC_STATUS
    group: Access
    default: ""
    description: >-
      Set to turn on the public status page.
  - name: MCP_PORT
    group: AI
    default: "9810"
    description: >-
      The port of the MCP server when ENABLE_MCP is 1.
---

# Homelab Monitor

Homelab Monitor is a dashboard for your home lab. It shows CPU, memory, disks, network, GPUs, Docker containers and local AI model servers, keeps months of history, and works out power use and cost.

## Features

- CPU, memory, disk, network and GPU with history
- Docker containers and systemd services, with start and stop
- Finds Ollama, vLLM and 30 more model servers
- Power use and cost reports
- Benchmarks for your local AI models
- A public status page and Prometheus metrics

## How to use

1. Open Homelab Monitor from the your dashboard.
2. Sign in with the password you typed.
3. Look at the Overview, then the Containers and GPU tabs.

## Before you install

Type a dashboard password in `ADMIN_PASSWORD` first: without one there is no sign-in, and the page can start and stop containers. It runs on the host network (port 7394) with host process access and the Docker socket, as upstream asks.
