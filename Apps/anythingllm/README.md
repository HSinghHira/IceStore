---
site: https://anythingllm.com/
source: https://github.com/Mintplex-Labs/anything-llm
keywords: [ai, chat, llm, rag, chat with documents, chatbot, ollama, ChatGPT]
screenshots: [Chatting with a document and asking the agent to search the web]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LLM_PROVIDER
    group: AI model
    default: ""
    description: >-
      The chat model provider, like ollama, openai, anthropic,
      lmstudio, gemini. Usually picked in the setup instead.
  - name: OLLAMA_BASE_PATH
    group: AI model
    default: ""
    description: >-
      Your Ollama address, like http://192.168.1.20:11434.
  - name: OLLAMA_MODEL_PREF
    group: AI model
    default: ""
    description: >-
      The Ollama model to use, like llama3.2.
  - name: OPEN_AI_KEY
    group: AI model
    default: ""
    description: >-
      Your OpenAI API key.
  - name: ANTHROPIC_API_KEY
    group: AI model
    default: ""
    description: >-
      Your Anthropic API key.
  - name: EMBEDDING_ENGINE
    group: Embeddings
    default: "native"
    description: >-
      How documents are turned into vectors: native (built
      in), ollama, openai...
  - name: VECTOR_DB
    group: Embeddings
    default: "lancedb"
    description: >-
      The vector database: lancedb (built in), chroma, qdrant,
      pgvector...
  - name: AUTH_TOKEN
    group: Security
    default: ""
    description: >-
      A single password for the whole app. You can also set it
      in Settings, Security.
  - name: DISABLE_TELEMETRY
    group: Privacy
    default: "false"
    description: >-
      true stops AnythingLLM's anonymous usage statistics.
  - name: WHISPER_PROVIDER
    group: Audio
    default: "local"
    description: >-
      Speech-to-text for audio and video files: local or
      openai.
---

# AnythingLLM

AnythingLLM is an all-in-one AI app. Put your documents, websites and notes into workspaces and chat with them using a local model (Ollama, LM Studio, LocalAI) or a hosted one (OpenAI, Anthropic, Gemini and many more). It has a built-in vector database, agents that can browse the web and use tools, multiple users, and an API and embeddable chat widget.

## Features

- Chat with PDFs, Word files, web pages, YouTube and more
- Works with Ollama, LM Studio and dozens of hosted model providers
- Built-in vector database (LanceDB), no setup needed
- AI agents with web browsing, tools and MCP servers
- Multiple users with roles, or a single password
- Developer API and an embeddable chat widget

## How to use

1. Open the app and follow the setup: pick your AI provider and model.
2. Set a password (or turn on multi-user mode) under Settings, Security.
3. Make a workspace, upload documents and start chatting.

## Before you install

Open the app soon after installing and set a password in Settings, Security: until then anyone on your network can use it and your AI keys.

AnythingLLM needs an AI model. Use a hosted one with an API key, or a local one like Ollama running on your network. The app is allowed up to 4 GB of memory.
