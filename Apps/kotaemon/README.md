---
site: https://github.com/Cinnamon/kotaemon
source: https://github.com/Cinnamon/kotaemon
screenshots: [Chat with documents, Answers with charts, Mind map, Embedding settings]
keywords: [kotaemon, rag, chat with documents, pdf, llm, ollama, openai]
variables:
  - name: OPENAI_API_BASE
    group: Models
    default: "https://api.openai.com/v1"
    description: >-
      The OpenAI-style address to use.
  - name: LOCAL_MODEL
    group: Models
    default: ""
    description: >-
      An Ollama model name to use for chat.
  - name: KH_FEATURE_USER_MANAGEMENT
    group: Users
    default: "true"
    description: >-
      Set to false for one user with no login.
---

# kotaemon

kotaemon is an open-source app for chatting with your documents (RAG). Upload PDFs and other files, and ask questions; it answers with citations that point to the right page. It works with OpenAI, Azure, Ollama and other model providers.

## Features

- Chat with PDFs and other documents
- Answers with citations and page previews
- OpenAI, Ollama and other providers
- Several users and private collections
- GraphRAG and hybrid search

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8279.
2. Sign in as admin with password admin and change it in Settings.
3. Add your model provider in Resources, then upload files and ask questions.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8279 after installing. Sign in as admin with the password admin, then change it at once in Settings. Add an OpenAI key or an Ollama address in Resources before you chat.
