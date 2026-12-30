---
source: https://github.com/ServiceStack/llms
screenshots: [Chat, Select a model, Projects]
keywords: [AI chat, LLM, ChatGPT, OpenAI API, gateway, OpenRouter, Ollama, Open WebUI]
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
  - name: GOOGLE_FREE_API_KEY
    group: Providers
    default: ""
    description: >-
      Your Google AI Studio API key.
  - name: GROQ_API_KEY
    group: Providers
    default: ""
    description: >-
      Your Groq API key.
  - name: GROK_API_KEY
    group: Providers
    default: ""
    description: >-
      Your xAI Grok API key.
  - name: MISTRAL_API_KEY
    group: Providers
    default: ""
    description: >-
      Your Mistral API key.
  - name: DASHSCOPE_API_KEY
    group: Providers
    default: ""
    description: >-
      Your Alibaba DashScope API key.
  - name: ZAI_API_KEY
    group: Providers
    default: ""
    description: >-
      Your Z.ai API key.
---

# llms.py

llms.py is a lightweight ChatGPT-style web interface and OpenAI-compatible API gateway for many AI providers, including OpenRouter, OpenAI, Anthropic, Google, Groq, Mistral and local Ollama models. Chat in the browser, compare models, track cost and usage on its dashboard, and point other apps at its single API.

## Features

- Chat UI for many providers and local models
- One OpenAI-compatible API for every provider
- Usage and cost analytics dashboard
- Agents, MCP tools and file attachments
- Chats kept on your own server

## How to use

1. Add at least one provider API key in the app settings, like OPENROUTER_API_KEY.
2. Open http://[ZIMAOS-IP-ADDRESS]:8673 in your browser.
3. Pick a model and start a chat.

## Before you install

llms.py has no sign-in by default, so anyone on your network can use it and your API keys. Add your provider API keys in the app settings. Other providers are listed on the llms.py page. More settings are in the Variables tab; add them in the app settings.
