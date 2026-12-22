---
name: ZimaTools
site: https://github.com/bobdivx/zimatools
source: https://github.com/bobdivx/zimatools
screenshots: [Home, GPU, MCP server, Apps]
keywords: [mcp, gpu, ai agents, ollama, nas management, docker management, Cursor, Grok]
services:
  - { name: Dashboard, path: /, icon: globe }
  - { name: MCP server, path: /mcp, icon: plug }
variables:
  - name: ZIMATOOLS_MCP_TOKEN
    group: Security
    default: ""
    description: >-
      The fixed Bearer token for MCP clients and scripts on your network. It
      is made on first start and saved as .mcp_token in the data folder. Only
      set it if you want your own (16 characters or more).
  - name: PUBLIC_BASE_URL
    group: Security
    default: ""
    description: >-
      Your public HTTPS address for ZimaTools, like
      https://zimatools.example.com. Needed for OAuth connectors such as
      Grok, which reach the app from the internet.
  - name: ZIMAOS_API_BASE
    group: ZimaOS
    default: http://127.0.0.1
    description: >-
      The ZimaOS API address for the file tools. Set it to
      http://[ZIMAOS-IP-ADDRESS] so the app can reach your box.
  - name: ZIMAOS_API_TOKEN
    group: ZimaOS
    default: ""
    description: >-
      A ZimaOS API token. The file tools only work with it.
  - name: ZIMAOS_SSH_HOST
    group: ZimaOS
    default: ""
    description: >-
      Your ZimaOS box's address for the tools that use SSH (only when Docker
      is not reachable through the socket).
  - name: ZIMAOS_SSH_USERNAME
    group: ZimaOS
    default: zimaos
    description: The SSH username for those tools.
  - name: ZIMAOS_SSH_PASSWORD
    group: ZimaOS
    default: ""
    description: The SSH password for those tools.
  - name: ZIMAOS_SSH_PORT
    group: ZimaOS
    default: "22"
    description: The SSH port for those tools.
  - name: IMAGE_WEBHOOK_SECRET
    group: Updates
    default: ""
    description: >-
      The secret for the image-update watchdog webhook. Left blank, the app
      makes one and shows it on the Apps page.
  - name: GITHUB_TOKEN
    group: Updates
    default: ""
    description: >-
      A GitHub token, so update checks don't hit GitHub's limit for
      anonymous requests.
  - name: ZIMATOOLS_GPU_YIELD_HEADROOM_MIB
    group: GPU
    default: ""
    description: >-
      Extra free VRAM, in MiB, the GPU arbiter keeps when it asks lower
      priority apps to give the GPU back.
---

# ZimaTools

ZimaTools turns your box into a small local AI server. A GPU arbiter shares one graphics card fairly between your media server, Ollama and AI agents, and an MCP server lets Grok, Cursor, Claude or any MCP client manage your Docker apps, files and GPU.

## Features

- GPU arbiter: apps ask for the GPU with a lease (VRAM, priority, time limit). Media playback wins over AI models, AI models win over background agents, and nobody runs out of memory
- MCP server over Streamable HTTP at `/mcp`, with tools for Docker containers, app updates with automatic rollback, the GPU, files and Docker config backups
- Dashboard with a live GPU and VRAM gauge and graph, who holds the GPU and who waits, running apps and an image-update watchdog
- OAuth 2.1 sign-in for remote AI connectors (Grok), or a fixed Bearer token on your home network
- English and French

## How to use

1. Open the app from your dashboard, or go to `http://[ZIMAOS-IP-ADDRESS]:7334`.
2. Sign in with the admin password. It is in `/DATA/AppData/zimatools/data/admin-password.txt` (open it with the Files app) and in the app log, unless you typed your own in `ZIMATOOLS_ADMIN_PASSWORD`.
3. Open `http://[ZIMAOS-IP-ADDRESS]:7334/mcp` in a browser for copy-paste setup for Cursor, Claude, Codex, VS Code and Grok.
4. Point your AI app at `http://[ZIMAOS-IP-ADDRESS]:7334/mcp` with the header `Authorization: Bearer <MCP TOKEN>`. The token is in the app log, in the box marked CREDENTIALS, and in `.mcp_token` in the data folder.

## Before you install

Leave `ZIMATOOLS_ADMIN_PASSWORD` blank and the app makes its own random admin password on first start; the MCP token is made for you too. The app mounts Docker's socket, which is full control of Docker on your box: use it on your home network only, and for Grok or other remote connectors put it behind HTTPS and set `PUBLIC_BASE_URL`. This is upstream's Docker install, which upstream now calls the legacy one: its native ZimaOS module (installed over SSH) can also read disk SMART and RAID health and run self-updates, which a container can't fully do. The file tools need `ZIMAOS_API_BASE` and `ZIMAOS_API_TOKEN`. GPU features need an NVIDIA card with the NVIDIA container runtime. It runs on amd64 (Intel/AMD) only, because upstream publishes no arm64 image. Eleven more settings are in the Variables tab and are added in the app settings.
