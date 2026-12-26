---
site: https://openclaw.ai/
source: https://github.com/openclaw/openclaw
keywords: [ai, assistant, agent, chatbot, llm, telegram, discord, whatsapp, ollama, ChatGPT]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: OPENCLAW_GATEWAY_TOKEN
    group: Server
    default: ""
    description: >-
      The Gateway sign-in token. Leave it out: one is made on first start and printed in the log. Every browser must pair again after it changes.
  - name: OPENAI_API_KEY
    group: Models
    default: ""
    description: >-
      OpenAI API key.
  - name: ANTHROPIC_API_KEY
    group: Models
    default: ""
    description: >-
      Anthropic API key.
  - name: GEMINI_API_KEY
    group: Models
    default: ""
    description: >-
      Google Gemini API key.
  - name: OPENROUTER_API_KEY
    group: Models
    default: ""
    description: >-
      OpenRouter API key.
  - name: XAI_API_KEY
    group: Models
    default: ""
    description: >-
      xAI API key.
  - name: MISTRAL_API_KEY
    group: Models
    default: ""
    description: >-
      Mistral API key.
  - name: GROQ_API_KEY
    group: Models
    default: ""
    description: >-
      Groq API key.
  - name: DEEPSEEK_API_KEY
    group: Models
    default: ""
    description: >-
      DeepSeek API key.
  - name: OLLAMA_API_KEY
    group: Models
    default: ""
    description: >-
      API key for an Ollama server that needs one.
  - name: TELEGRAM_BOT_TOKEN
    group: Channels
    default: ""
    description: >-
      Telegram bot token, for a channel added with --use-env.
  - name: DISCORD_BOT_TOKEN
    group: Channels
    default: ""
    description: >-
      Discord bot token, for a channel added with --use-env.
  - name: SLACK_BOT_TOKEN
    group: Channels
    default: ""
    description: >-
      Slack bot token.
  - name: SLACK_APP_TOKEN
    group: Channels
    default: ""
    description: >-
      Slack app-level token.
  - name: OTEL_EXPORTER_OTLP_ENDPOINT
    group: Server
    default: ""
    description: >-
      OpenTelemetry endpoint to send traces, metrics and logs to.
---

# OpenClaw

OpenClaw is a personal AI assistant you run yourself. Its Gateway connects a model of your choice (OpenAI, Anthropic, Gemini, OpenRouter, a local Ollama and more) to chat apps like Telegram, Discord, Slack and WhatsApp, and to a Control UI in your browser where you chat, schedule automations, add skills and watch sessions. It keeps memory and a workspace for each agent.

## Features

- Chat with your assistant in the browser Control UI
- Telegram, Discord, Slack, WhatsApp and more as chat channels
- Any model: OpenAI, Anthropic, Gemini, OpenRouter or local Ollama
- Automations and scheduled jobs
- Skills, plugins, memory and a workspace for each agent
- Usage and session history

## How to use

1. Open OpenClaw from your dashboard.
2. Paste the Gateway token from the app's log, then approve this browser once.
3. Set up a model under Settings, then start chatting.

## Before you install

OpenClaw signs in with a Gateway token that is made on first start and printed in the app's log. A new browser on your network must then be approved once from a ZimaOS terminal with the command the page shows, like `docker exec -it -u node openclaw openclaw devices approve <id>`. Upstream says plain http is fine on a home network you trust; some features such as passkeys need https. Add a model in the Control UI or an API key in the Variables tab.
