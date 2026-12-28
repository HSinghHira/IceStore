---
site: https://github.com/nearai/ironclaw
source: https://github.com/nearai/ironclaw
keywords: [AI assistant, agent, OpenClaw, chatbot, Ollama, OpenAI, Anthropic, Rust, sandbox]
variables:
  - name: LLM_BASE_URL
    group: AI provider
    default: ""
    description: >-
      Base address for openai_compatible or a custom endpoint.
  - name: OLLAMA_BASE_URL
    group: AI provider
    default: ""
    description: >-
      Address of your Ollama server, for example http://192.168.1.10:11434.
  - name: OPENROUTER_API_KEY
    group: AI provider
    default: ""
    description: >-
      OpenRouter API key, when LLM_BACKEND is openrouter.
  - name: ANTHROPIC_API_KEY
    group: AI provider
    default: ""
    description: >-
      Anthropic API key, when LLM_BACKEND is anthropic.
  - name: NEARAI_API_KEY
    group: AI provider
    default: ""
    description: >-
      NEAR AI API key, when LLM_BACKEND is nearai.
  - name: IRONCLAW_REBORN_WEBUI_TOKEN
    group: Security
    default: ""
    description: >-
      Web chat sign-in token (at least 32 characters). Blank uses the one made on
      the first start.
  - name: IRONCLAW_REBORN_LOG
    group: Logs
    default: "info"
    description: >-
      Log level (error, warn, info, debug).
---

# IronClaw

IronClaw is a personal AI assistant that runs on your own server. Chat with it in the browser, give it skills, tools and routines, and let it remember what matters. It runs tools in a WebAssembly sandbox with capability-based permissions, so an extension only gets the access you grant. Use OpenAI, Anthropic, OpenRouter, Ollama, NEAR AI or any OpenAI-compatible server.

## Features

- Web chat with live streaming
- Memory, jobs, logs and routines
- Skills and extensions from IronHub
- WebAssembly sandbox for tools
- OpenAI, Anthropic, OpenRouter, Ollama and NEAR AI
- Telegram and Slack channels

## How to use

1. Set LLM_BACKEND, LLM_API_KEY and LLM_MODEL in the app settings.
2. Open IronClaw and sign in with the web chat token from the app's log or the data folder.
3. Chat with your assistant, and add skills and routines.

## Before you install

Sign in with the web chat token. It is made on the first start, shown in the app's log and kept in /DATA/AppData/ironclaw/data/.icestore-secrets.env. Set LLM_BACKEND, LLM_API_KEY and LLM_MODEL in the app settings, or chats will fail until an AI provider is set.
