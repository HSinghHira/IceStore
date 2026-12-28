---
site: https://github.com/nullclaw/nullclaw
source: https://github.com/nullclaw/nullclaw
keywords: [AI assistant, agent, Telegram bot, OpenRouter, Ollama, Zig, OpenClaw, automation]
variables:
  - name: NULLCLAW_TEMPERATURE
    group: Model
    default: ""
    description: >-
      Sampling temperature for the model.
  - name: NULLCLAW_GATEWAY_TOKEN
    group: Security
    default: ""
    description: >-
      Token for the web channel (/ws). Blank uses the one made on the first start.
---

# NullClaw

NullClaw is a small, fast AI assistant runtime in a single static binary. It connects an AI model of your choice (OpenRouter, OpenAI, Anthropic, Ollama or any OpenAI-compatible server) to chat channels like Telegram, Discord, Slack, Signal and Matrix, to webhooks and to a scheduler, with tools, memory and sandboxing built in. The gateway asks for pairing or a token, so only your own devices and scripts can talk to it.

## Features

- Single small binary, low memory use
- Works with OpenRouter, OpenAI, Anthropic, Ollama and more
- Channels for Telegram, Discord, Slack, Signal and Matrix
- Webhooks, scheduler and heartbeat tasks
- Tools, memory backends and sandboxing
- Pairing and token auth on the gateway

## How to use

1. Set NULLCLAW_API_KEY (and NULLCLAW_PROVIDER and NULLCLAW_MODEL) in the app settings.
2. Open the container's terminal and run nullclaw onboard --channels-only to connect Telegram, Discord, Slack or another chat app.
3. Chat with your assistant there, or run nullclaw agent in the terminal.

## Before you install

The gateway waits until you set NULLCLAW_API_KEY in the app settings, or make a config.json with nullclaw onboard in the container's terminal. The gateway token for the web channel is made on the first start and kept in the data folder as NULLCLAW_GATEWAY_TOKEN in .icestore-secrets.env. Webhook callers pair first with the /pair flow.
