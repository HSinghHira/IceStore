---
site: https://github.com/clusterzx/paperless-ai
source: https://github.com/clusterzx/paperless-ai
screenshots: [Dashboard, Chat, Documents]
keywords: [paperless-ai, paperless-ngx, documents, ai, ocr, tagging, ollama, openai]
variables:
  - name: PAPERLESS_API_URL
    group: Paperless-ngx
    default: ""
    description: >-
      Your Paperless-ngx address, like http://[ZIMAOS-IP-ADDRESS]:8000.
      Also set in the setup wizard.
  - name: PAPERLESS_API_TOKEN
    group: Paperless-ngx
    default: ""
    description: >-
      An API token from Paperless-ngx. Also set in the setup wizard.
  - name: AI_PROVIDER
    group: AI
    default: "openai"
    description: >-
      Which AI service to use: openai, ollama, azure or custom.
  - name: OLLAMA_API_URL
    group: AI
    default: ""
    description: >-
      Your Ollama address, like http://[ZIMAOS-IP-ADDRESS]:11434.
  - name: OLLAMA_MODEL
    group: AI
    default: ""
    description: >-
      The Ollama model to use, like qwen3:8b.
  - name: OCR_ENABLED
    group: OCR
    default: "false"
    description: >-
      true reads poor scans again with the built-in OCR.
  - name: TRUST_PROXY
    group: Server
    default: ""
    description: >-
      Number of reverse proxies in front, like 1, if you use one.
---

# Paperless-AI

Paperless-AI adds AI to Paperless-ngx. It reads each new document and fills in the title, tags, correspondent, document type and dates for you, using OpenAI, Ollama or another AI service. You can also chat with your documents and search them by meaning. A setup wizard in the browser connects it to Paperless-ngx.

## Features

- Automatic titles, tags, correspondents and dates
- Works with OpenAI, Ollama, Azure and other AI services
- Chat with your documents
- Manual review before changes, if you like
- Built-in OCR for poor scans
- Setup wizard and its own login

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8227 and make your login in the setup wizard.
2. Enter your Paperless-ngx address and an API token from Paperless-ngx.
3. Pick an AI service (OpenAI, Ollama and others) and save.

## Before you install

You need Paperless-ngx running, and an AI service such as OpenAI or Ollama. After installing, open http://[ZIMAOS-IP-ADDRESS]:8227 soon: the first person there makes the login. In Paperless-ngx, make an API token for Paperless-AI under your profile.
