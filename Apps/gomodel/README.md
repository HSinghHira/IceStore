---
site: https://gomodel.enterpilot.io
source: https://github.com/ENTERPILOT/GoModel
screenshots: [Dashboard audit logs]
keywords: [ai gateway, llm proxy, openai api, anthropic, ollama, cost tracking, LiteLLM, OpenRouter]
services:
  - { name: Dashboard, path: /admin/dashboard, icon: globe }
  - { name: API, path: /v1, icon: code }
variables:
  - name: OPENAI_API_KEY
    group: Providers
    default: ""
    description: >-
      Your OpenAI API key.
  - name: ANTHROPIC_API_KEY
    group: Providers
    default: ""
    description: >-
      Your Anthropic API key.
  - name: GEMINI_API_KEY
    group: Providers
    default: ""
    description: >-
      Your Google Gemini API key.
  - name: OPENROUTER_API_KEY
    group: Providers
    default: ""
    description: >-
      Your OpenRouter API key.
  - name: GROQ_API_KEY
    group: Providers
    default: ""
    description: >-
      Your Groq API key.
  - name: OLLAMA_BASE_URL
    group: Providers
    default: ""
    description: >-
      Address of your Ollama server, like http://192.168.1.20:11434/v1.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
  - name: SWAGGER_ENABLED
    group: Features
    default: "false"
    description: >-
      Set to true to show the API docs page.
  - name: MCP_ENABLED
    group: Features
    default: "true"
    description: >-
      Set to false to turn off the MCP gateway.
---

# GoModel

GoModel is an AI gateway written in Go. Point your apps and coding agents at it and it forwards each request to OpenAI, Anthropic, Gemini, Groq, OpenRouter, Ollama and many more, with one API, one key and a dashboard of tokens and costs.

## Features

- One OpenAI-compatible and Anthropic-compatible API
- Dashboard with usage, tokens and estimated costs
- Virtual models, fallbacks and per-user keys
- MCP gateway for your tools
- Works with Claude Code, Codex, Cursor, n8n and others

## How to use

1. Open GoModel from the your dashboard.
2. Sign in to the dashboard with your GOMODEL_MASTER_KEY.
3. Add a provider and its API key, then point your apps at http://[ZIMAOS-IP-ADDRESS]:7714/v1.

## Before you install

**You must set `GOMODEL_MASTER_KEY` first.** Replace `CHANGEME_PASSWORD` with a long password of your own: without a master key GoModel answers anyone. Providers and their API keys are added in the dashboard at `http://[ZIMAOS-IP-ADDRESS]:7714/admin/dashboard`, or as variables in the app settings (Variables tab). Apps call it at `http://[ZIMAOS-IP-ADDRESS]:7714/v1`.
