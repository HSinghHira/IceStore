---
site: https://github.com/stffnb/edentext
source: https://github.com/stffnb/edentext
screenshots: [Newsletter, Thesis, Dark mode]
keywords: [word processor, docx, odt, documents, writing, editor, Microsoft Word, LibreOffice]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: EDENTEXT_AI_ENABLED
    group: AI
    default: ""
    description: >-
      true turns on AI help.
  - name: EDENTEXT_AI_PROVIDER
    group: AI
    default: ""
    description: >-
      openai or anthropic.
  - name: EDENTEXT_AI_ENDPOINT
    group: AI
    default: ""
    description: >-
      The address of an OpenAI-compatible API, like http://[ZIMAOS-IP-
      ADDRESS]:11434/v1 for Ollama.
  - name: EDENTEXT_AI_MODEL
    group: AI
    default: ""
    description: >-
      The model name.
  - name: EDENTEXT_AI_PROXY_UPSTREAM
    group: AI
    default: ""
    description: >-
      Send AI calls through the EdenText server to this address, so the
      key stays on the server.
---

# EdenText

EdenText is a word processor that runs in your browser. Open and save Word and LibreOffice files, lay out pages with columns, headers and footnotes, and write with formulas and tables. Your files stay on your own computer.

## Features

- Opens and saves docx, odt and PDF
- Pages with columns, headers, footers and footnotes
- Tables, images, formulas and comments
- Styles, a table of contents and track changes
- Optional AI help with your own model
- Works offline once loaded

## How to use

1. Open EdenText from the your dashboard.
2. Start a new document or open a docx or odt file.
3. Save it back to your computer.

## Before you install

Nothing needs to be set. EdenText runs in your browser and works with files on your own computer; nothing is stored on the server. A few browser features (like opening a folder directly) need HTTPS, so put a reverse proxy with a domain in front if you want them.
