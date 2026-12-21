---
site: https://www.open-notebook.ai
source: https://github.com/lfnovo/open-notebook
keywords: [ai, research, notes, notebooks, podcasts, NotebookLM]
screenshots: [Notebook]
services:
  - { name: Web app, path: /, icon: globe }
  - { name: API docs, path: /api/docs, icon: code }
variables:
  - name: OPEN_NOTEBOOK_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Your own password for the app and the API. Leave it out to keep the one made on first start (shown in the CREDENTIALS box). Set it to off to turn sign-in off.
  - name: OPEN_NOTEBOOK_ENCRYPTION_KEY
    group: Sign-in
    default: ""
    description: >-
      The key that encrypts the AI provider keys saved in the database. It is made on first start; only set it to bring back a key from an older install, and never change it afterwards.
  - name: OPEN_NOTEBOOK_ENABLE_DOCLING
    group: Features
    default: "false"
    description: >-
      Set to true to install Docling on start, for better PDF and image reading with OCR. The first start then downloads a few GB.
  - name: OPEN_NOTEBOOK_ENABLE_CRAWL4AI
    group: Features
    default: "false"
    description: >-
      Set to true to install Crawl4AI and a browser on start, for web pages that need JavaScript.
  - name: CRAWL4AI_API_URL
    group: Features
    default: ""
    description: >-
      The address of a Crawl4AI server to use instead of installing one, like http://192.168.1.20:11235.
  - name: OPEN_NOTEBOOK_CHUNK_SIZE
    group: Features
    default: "400"
    description: >-
      Size, in tokens, of the pieces sources are cut into for search.
  - name: OPEN_NOTEBOOK_WORKER_MAX_TASKS
    group: Features
    default: "5"
    description: >-
      How many background jobs run at once. Set to 1 when you use one local model on a small machine.
  - name: OPEN_NOTEBOOK_MAX_UPLOAD_SIZE_MB
    group: Features
    default: "100"
    description: >-
      Largest file, in MB, that can be uploaded.
---

# Open Notebook

Open Notebook is a private alternative to Google's NotebookLM. Add PDFs, web pages, videos and audio to a notebook, then chat with them, search them, take notes and turn them into podcasts, using the AI provider of your choice.

## Features

- Notebooks of sources: PDFs, documents, web pages, YouTube and audio
- Chat and ask questions with answers that cite your sources
- Full-text and vector search across everything
- Podcasts made from your notes, with several speakers
- Works with OpenAI, Anthropic, Google, Groq, Ollama, LM Studio and many more
- Password sign-in and a REST API

## How to use

1. Open the app's logs and copy the password from the box marked CREDENTIALS.
2. Open Open Notebook, sign in, and add an AI provider under Manage > Models.
3. Create a notebook, add sources and start asking questions.

## Before you install

Nothing has to be set first. On the first start the app makes its own encryption key and password and keeps them in `/DATA/AppData/open-notebook/data/.icestore`; the password is printed in the app's logs, in the box marked CREDENTIALS. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7280`, then add an AI provider under Manage > Models (an API key, or your Ollama app's address) and pick the default models. SurrealDB, the API, the background worker and the web app all run inside this one app, and the browser reaches the API through the same port, so it works from any address or behind a reverse proxy. Back up both folders (`data` and `db`). The first start takes about a minute.
