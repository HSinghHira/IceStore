---
source: https://github.com/worph/Aube
keywords: [morning brief, news, ai, daily digest, summary, briefing]
screenshots: [Briefs, Admin chat and memory, Master prompt]
services:
  - { name: Web App, path: /, icon: monitor }
  - { name: MCP endpoint, path: /mcp, icon: code }
variables:
  - name: AUBE_PUBLIC_URL
    group: General
    default: ""
    description: >-
      Set only if notification links must use another address than
      PUBLIC_URL. Settings, then Schedule, then Public URL in Aube wins over
      both.
---

# Aube

Aube is a self-hosted morning brief. Each night it gives an LLM your master prompt ("organise my day, sport on Monday, check my calendar, mail and Trello") together with Aube's memory. The LLM gathers what it needs with the tools it is connected to, and in the morning one brief with a timeline of your day is waiting, with a notification.

You bring the LLM: any OpenAI-compatible API (a cloud service or a model on your own machine), plus any MCP servers for your mail, calendar or tasks. IceStore adds a password sign-in in front of Aube.

## Features

- A master prompt in your own words, with versions and a preview
- One brief a day, with a timeline of events and a proposed plan
- A memory folder of notes the AI reads and updates
- An admin chat that helps set everything up
- Web push notifications and an evening preview with a wake-up time
- Its own MCP endpoints for other assistants

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7177` and sign in with the login from the app log (CREDENTIALS).
2. Open **Settings** and connect your LLM (base URL, model and key).
3. Write your master prompt and press **Preview**.
4. Set the time the brief is prepared and sent in **Settings > Schedule**.

## Before you install

**Aube needs an LLM.** Any OpenAI-compatible API works: a cloud service, or a model on your own machine (like Ollama or LM Studio). Its key goes in `LLM_API_KEY` or in Aube under **Settings > Secrets**. To let the AI read your mail, calendar or tasks, add their MCP servers under **Settings**.

**Sign-in.** Aube has no accounts of its own; IceStore puts a password in front of it. The login is in the **CREDENTIALS** box in the app logs and the password in `.icestore-password` in `/DATA/AppData/aube/data` (open it with the Files app). Aube's MCP endpoints (`/mcp`, `/mcp/admin`) skip that password: they are off until you turn them on in Settings, and then need their own token (in `secrets.env` in the same folder).

Set `PUBLIC_URL` to your ZimaOS IP so notification links open Aube. Phone notifications need https: put Aube behind a reverse proxy (such as Nginx Proxy Manager) with your own domain to turn them on. Upstream has not chosen a license yet.
