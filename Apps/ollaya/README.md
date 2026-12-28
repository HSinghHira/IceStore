---
site: https://ollaya.dev/
source: https://github.com/ollaya-dev/ollaya
keywords: [AI, decision models, classification, guardrails, routing, local AI, Ollama, TypeSafe]
variables:
  - name: OLLAYA_API_KEY
    group: Security
    default: ""
    description: >-
      Your own API key. Blank uses the one made on the first start; none turns the
      key off.
  - name: OLLAYA_READ_ONLY
    group: Security
    default: "false"
    description: >-
      true blocks pull, create, copy and delete over HTTP.
  - name: OLLAYA_ORIGINS
    group: Security
    default: ""
    description: >-
      Extra allowed browser origins.
  - name: OLLAYA_KEEP_ALIVE
    group: Models
    default: "5m"
    description: >-
      How long a model stays loaded after a request.
  - name: OLLAYA_MAX_LOADED_MODELS
    group: Models
    default: "3"
    description: >-
      Most models loaded at once.
  - name: OLLAYA_PRELOAD
    group: Models
    default: ""
    description: >-
      Comma-separated models to load at start.
  - name: OLLAYA_THREADS
    group: Models
    default: ""
    description: >-
      CPU threads per loaded model.
  - name: OLLAYA_HF_TOKEN
    group: Downloads
    default: ""
    description: >-
      Hugging Face token for gated weights.
  - name: OLLAYA_LOG
    group: Logs
    default: "info"
    description: >-
      Log level: error, warn, info, debug or trace.
---

# Ollaya

Ollaya serves open decision models: you send a state (a message, an email, a ticket or any JSON) with typed questions, and get calibrated yes/no, choice or number answers back in milliseconds, without generating text. Use it for routing, guardrails, triage and tool approval in your own apps and agents. It pulls models by name like Ollama and speaks the TypeSafe (Jev) API, so existing SDK code can point at it.

## Features

- Typed questions in, calibrated answers out
- Pull open decision models by name
- TypeSafe-compatible /v1/decisions API
- MCP server for AI coding tools
- CPU with ONNX Runtime or llama.cpp
- Modelfiles and calibration on your data

## How to use

1. Open the app log and copy the API key from the CREDENTIALS box.
2. Download the recommended model: curl -H "Authorization: Bearer YOUR-KEY" -d '{"model": "winnow:e4b"}' http://[ZIMAOS-IP-ADDRESS]:8400/api/pull
3. Point your SDK at http://[ZIMAOS-IP-ADDRESS]:8400 with the key as a Bearer token.
4. Send states and questions to /api/decide or /v1/decisions.

## Before you install

Ollaya has no web page; it is an API. The API key is in the CREDENTIALS box of the app log. This image runs on the CPU. The recommended model is a 4B-class model, so give it at least 8 GB of free memory.
