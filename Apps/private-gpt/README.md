---
site: https://privategpt.dev/
source: https://github.com/zylon-ai/private-gpt
screenshots: [Chat with tools, API debugger]
keywords: [chat with documents, rag, ai, llm, ollama, document search, ChatGPT]
variables:
  - name: OPENAI_API_KEY
    group: Models
    default: ""
    description: >-
      API key for your model server
  - name: PGPT_ASSISTANT_NAME
    group: Chat
    default: "PrivateGPT"
    description: >-
      The assistant's name.
  - name: PGPT_RETRIEVAL_TOP_K
    group: Chat
    default: "32"
    description: >-
      How many document passages to look at for an answer.
  - name: PGPT_UI_ENABLED
    group: Server
    default: "true"
    description: >-
      Set false to turn the chat page off and keep only the API.
  - name: PGPT_SWAGGER_ENABLED
    group: Server
    default: "true"
    description: >-
      Show the API docs at /docs.
  - name: PGPT_CORS_ENABLED
    group: Server
    default: "true"
    description: >-
      Allow web pages on other addresses to call the API.
  - name: DEBUG_MODE
    group: Server
    default: "false"
    description: >-
      Set true for more detail in the log.
---

# PrivateGPT

PrivateGPT is an API and chat page for asking questions about your own documents with AI, without sending them to the cloud. Upload files and it indexes them, finds the right passages and answers with citations, using a model server you run, like Ollama or llama.cpp. It also supports tools, MCP connectors and databases.

## Features

- Upload documents and ask questions about them
- Answers with citations
- Works with Ollama, llama.cpp, vLLM and other OpenAI-style servers
- Tools, MCP connectors and skills
- API with Swagger docs

## How to use

1. Install Ollama (or another model server) and pull a chat model and an embedding model.
2. Open http://[ZIMAOS-IP-ADDRESS]:8377/ui.
3. Pick a model, upload documents and ask about them.

## Before you install

PrivateGPT needs a model server. By default it uses Ollama on this box. Pull a chat model and an embedding model, like mxbai-embed-large, in Ollama first. There is no login, so keep it on your home network.
