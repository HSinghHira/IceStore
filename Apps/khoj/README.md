---
site: https://khoj.dev
source: https://github.com/khoj-ai/khoj
screenshots: [Chat, Agents]
keywords: [ai assistant, chat with documents, rag, semantic search, llm, ollama, ChatGPT, Perplexity, Notion AI]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: OPENAI_BASE_URL
    group: AI models
    default: ""
    description: >-
      Address of an OpenAI compatible server, like Ollama at
      http://192.168.1.20:11434/v1/.
  - name: ANTHROPIC_API_KEY
    group: AI models
    default: ""
    description: >-
      Your Anthropic API key.
  - name: GEMINI_API_KEY
    group: AI models
    default: ""
    description: >-
      Your Google Gemini API key.
  - name: KHOJ_ADMIN_EMAIL
    group: Admin page
    default: "admin@example.com"
    description: >-
      Email for the admin page.
  - name: KHOJ_ADMIN_PASSWORD
    group: Admin page
    default: ""
    description: >-
      Password for the admin page. Leave empty for a random one.
  - name: KHOJ_SEARXNG_URL
    group: Web search
    default: ""
    description: >-
      Address of a SearXNG server for web search.
  - name: SERPER_DEV_API_KEY
    group: Web search
    default: ""
    description: >-
      Serper API key for web search.
  - name: KHOJ_TELEMETRY_DISABLE
    group: General
    default: ""
    description: >-
      Set True to turn off usage telemetry.
---

# Khoj

Khoj is an AI second brain. Chat with local or online models about your own notes and documents, search them by meaning, get answers with web results, and schedule research tasks. Use OpenAI, Anthropic, Gemini or a local Ollama. PostgreSQL with vector search runs inside the app.

## Features

- Chat with your PDFs, Markdown, Word and Org files
- Semantic search across your documents
- Works with OpenAI, Anthropic, Gemini and Ollama
- Custom agents and scheduled automations
- Apps for desktop, Obsidian, Emacs and phone

## How to use

1. Open Khoj from the your dashboard.
2. Add an AI model, with an API key in the app settings or on the admin page.
3. Upload documents and start chatting.

## Before you install

Khoj runs as a single user with no sign-in, so keep it on your home network. Chat needs an AI model: set `OPENAI_API_KEY`, `ANTHROPIC_API_KEY` or `GEMINI_API_KEY`, or point `OPENAI_BASE_URL` at a local Ollama, like `http://192.168.1.20:11434/v1/`. The admin page password is in the CREDENTIALS banner in the app's logs. Set `KHOJ_DOMAIN` to your ZimaOS IP if the admin page refuses to sign in.
