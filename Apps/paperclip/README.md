---
site: https://paperclip.ing
source: https://github.com/paperclipai/paperclip
screenshots: [Dashboard, Task]
keywords: [AI agents, agent orchestration, coding agents, Claude Code, Codex, OpenCode, task board, automation]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ANTHROPIC_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your Anthropic API key, for Claude Code agents.
  - name: OPENAI_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your OpenAI API key, for Codex agents.
  - name: PAPERCLIP_ALLOWED_HOSTNAMES
    group: Server
    default: ""
    description: >-
      More host names Paperclip answers to besides the one in
      PAPERCLIP_PUBLIC_URL, comma separated, like a Tailscale name.
  - name: PAPERCLIP_DEPLOYMENT_EXPOSURE
    group: Server
    default: "private"
    description: >-
      private for your home network. Set to public only behind HTTPS on
      the internet; the first admin is then made with the command line.
  - name: PAPERCLIP_DEPLOYMENT_MODE
    group: Server
    default: "authenticated"
    description: >-
      authenticated asks everyone to sign in. local_trusted turns sign-in
      off; only use it on a machine nobody else can reach.
  - name: BETTER_AUTH_TRUSTED_ORIGINS
    group: Server
    default: ""
    description: >-
      More web addresses allowed to sign in, comma separated.
  - name: BETTER_AUTH_SECRET
    group: Secrets
    default: ""
    description: >-
      Signs sign-in sessions. Made on first start and kept in
      icestore-secrets.env; don't change it afterwards.
---

# Paperclip

Paperclip is a board for running AI agents such as Claude Code, Codex and OpenCode. Give them roles, goals and tasks, watch their runs, set budgets and approve what they do. The Claude, Codex and OpenCode command-line tools and a PostgreSQL database are already inside.

## Features

- Agents with roles like CEO, CTO and engineer, and an org chart
- Tasks, sub-tasks, goals, projects and routines
- Live runs, workspaces and code diffs for every task
- Budgets, spending and approvals before agents act
- Works with Claude Code, Codex, OpenCode and more
- Built-in database with hourly backups

## How to use

1. Set `PAPERCLIP_PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7902` with your ZimaOS IP.
2. Open Paperclip and create your account.
3. Choose Claim this instance to become the admin, then follow the setup steps.

## Before you install

**You must set `PAPERCLIP_PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7902`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7902`. Paperclip only accepts sign-ins at that address; until it is set, it only works on the ZimaOS machine itself.

Upstream's image is very large (about 17 GB) because it carries the agent tools, so the first download takes a while. The auth secrets are made on the first start and kept in `icestore-secrets.env` in the data folder. Agents need an API key, such as `ANTHROPIC_API_KEY` or `OPENAI_API_KEY`; this and more settings are in the Variables tab and are added in the app settings.
