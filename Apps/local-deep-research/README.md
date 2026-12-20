---
source: https://github.com/LearningCircuit/local-deep-research
keywords: [ai, research, deep research, reports, llm, Perplexity]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LDR_LLM_OLLAMA_URL
    group: AI
    default: "http://localhost:11434"
    description: >-
      Your Ollama address, like http://192.168.1.20:6844. Can also
      be set in Settings.
  - name: LDR_SEARCH_ENGINE_WEB_SEARXNG_DEFAULT_PARAMS_INSTANCE_URL
    group: Search
    default: ""
    description: >-
      Your SearXNG address, like http://192.168.1.20:6116.
  - name: LDR_WEB_PORT
    group: Advanced
    default: "5000"
    description: >-
      Keep 5000.
---

# Local Deep Research

Local Deep Research runs many searches for one question, reads the results and writes a report with sources. It works with local models through Ollama or with cloud models, searches the web, arXiv, PubMed, Wikipedia and your own documents, and keeps every user's data in an encrypted database.

## Features

- Quick summaries or long, detailed reports with citations
- Search the web (SearxNG and others), arXiv, PubMed, Wikipedia and GitHub
- Search your own documents too
- Ollama, LM Studio, OpenAI, Anthropic, Gemini and more
- Several users, each with an encrypted database

## How to use

1. Open Local Deep Research and make an account.
2. In Settings, set your AI provider (Ollama on ZimaOS is http://[ZIMAOS-IP-ADDRESS]:6844).
3. Ask a research question and pick a quick summary or a full report.

## Before you install

Make your account right after installing. Each account's data is kept in its own encrypted database; if you forget the password, that data can't be recovered.

It needs an AI model (Ollama on ZimaOS or a cloud key) and a search engine. SearXNG from IceStore works well; set both in Settings or in the variables below.
