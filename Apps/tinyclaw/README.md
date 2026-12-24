---
site: https://github.com/warengonzaga/tinyclaw
source: https://github.com/warengonzaga/tinyclaw
keywords: [ai assistant, chatbot, llm, ollama, memory, agent, ChatGPT]
services:
  - { name: Web page, path: /, icon: globe }
---

# Tiny Claw

Tiny Claw is a personal AI companion that runs on your server. It remembers what you tell it, learns how you like to work and sends easy questions to cheap models and hard ones to strong models. It starts with Ollama Cloud's free tier and also works with OpenAI and Anthropic.

## Features

- Chat page with a Discord-like layout
- Long-term memory stored in SQLite
- Smart routing between cheap and strong models
- Ollama Cloud, OpenAI and Anthropic, with fallback
- Encrypted storage for your API keys

## How to use

1. Open Tiny Claw from the your dashboard.
2. Follow the setup steps and add your Ollama Cloud or other API key.
3. Start chatting.

## Before you install

Tiny Claw sets itself up in the browser: open `http://[ZIMAOS-IP-ADDRESS]:7713` and follow the steps. It needs an AI key; a free Ollama Cloud account works. Your chats, memory and keys are kept in the app's data folder.
