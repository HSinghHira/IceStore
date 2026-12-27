---
site: https://huggingface.co/chat
source: https://github.com/huggingface/chat-ui
keywords: [chat ui, huggingchat, llm, chatgpt, ollama, openai, ai chat]
variables:
  - name: MODELS
    group: Models
    default: ""
    description: >-
      A JSON list of models to show, if you do not want the server's
      full list.
  - name: PUBLIC_APP_NAME
    group: Web
    default: "ChatUI"
    description: >-
      The name shown in the page.
  - name: MONGODB_URL
    group: Database
    default: ""
    description: >-
      An outside MongoDB to use instead of the one inside.
---

# HuggingChat UI

Chat UI is the open-source app behind HuggingChat. It gives you a clean chat page for any OpenAI-compatible model server, such as Ollama, llama.cpp, vLLM, OpenRouter or OpenAI, with saved chats, web search and file uploads. This image has MongoDB inside for the chat history.

## Features

- Works with any OpenAI-compatible server
- Saved conversations
- File uploads and tools
- Several models to pick from
- MongoDB inside, no extra setup

## How to use

1. Set OPENAI_BASE_URL (and OPENAI_API_KEY if your server needs one) in the app settings.
2. Open http://[ZIMAOS-IP-ADDRESS]:8288.
3. Pick a model and start chatting.

## Before you install

Set OPENAI_BASE_URL to your model server first, for example http://[ZIMAOS-IP-ADDRESS]:11434/v1 for Ollama. Open http://[ZIMAOS-IP-ADDRESS]:8288 after that.
