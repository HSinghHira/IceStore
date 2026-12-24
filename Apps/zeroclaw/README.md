---
source: https://github.com/zeroclaw-labs/zeroclaw
keywords: [ai assistant, ai agent, llm, chatbot, telegram bot, mcp, automation, OpenClaw]
services:
  - { name: Dashboard, path: /, icon: globe }
variables:
  - name: ZEROCLAW_providers__models__openrouter__default__api_key
    group: AI provider
    default: ""
    description: >-
      Your OpenRouter API key, so ZeroClaw can use AI models. Leave it
      out if you set up a provider in the dashboard.
  - name: ZEROCLAW_providers__models__openrouter__default__model
    group: AI provider
    default: ""
    description: >-
      The OpenRouter model to use, like anthropic/claude-sonnet-5-6.
      Empty uses ZeroClaw's default.
  - name: ZEROCLAW_providers__models__anthropic__default__api_key
    group: AI provider
    default: ""
    description: >-
      An Anthropic API key, to use Claude directly.
  - name: ZEROCLAW_providers__models__openai__default__api_key
    group: AI provider
    default: ""
    description: >-
      An OpenAI API key, to use OpenAI directly.
  - name: ZEROCLAW_gateway__require_pairing
    group: Gateway
    default: "true"
    description: >-
      Keep true so the dashboard and API need the pairing code. Set to
      false only behind a reverse proxy that asks for a sign-in.
---

# ZeroClaw

ZeroClaw is a lightweight AI assistant runtime written in Rust. It runs agents that can chat, use tools, remember things and run on a schedule, and connects them to Telegram, Discord, Slack and more. The web dashboard lets you chat, browse memory, edit the config and manage scheduled jobs.

## Features

- Works with OpenRouter, OpenAI, Anthropic, Gemini, Ollama and other providers
- Chat channels: Telegram, Discord, Slack, Matrix, LINE and more
- Long-term memory, tools, MCP and scheduled (cron) jobs
- Approval for risky actions, with sandboxing and tool receipts
- Web dashboard and HTTP/WebSocket API
- Uses very little memory

## How to use

1. Open the app's log and copy the pairing code.
2. Open ZeroClaw and enter the pairing code.
3. Add your AI provider key in the config (or set it before install), then start chatting.

## Before you install

Add `ZEROCLAW_providers__models__openrouter__default__api_key` with your OpenRouter API key in the app settings, or leave it out and set a provider up later in the dashboard's config (any setting in `config.toml` can also be set as `ZEROCLAW_<path with __>`). The dashboard at `http://[ZIMAOS-IP-ADDRESS]:7460` asks for the one-time pairing code that ZeroClaw prints in the app log on the first start; you can print a new one with `zeroclaw gateway get-paircode` in the container. More settings are in the Variables tab and are added in the app settings.
