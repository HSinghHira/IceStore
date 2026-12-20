---
site: https://localai.io
source: https://github.com/mudler/LocalAI
keywords: [ai, llm, local ai, openai api, models, image generation, Ollama, OpenAI]
services:
  - { name: Web page, path: /, icon: globe }
  - { name: OpenAI-compatible API, path: /v1, icon: plug }
variables:
  - name: LOCALAI_API_KEY
    group: Sign-in
    default: ""
    description: >-
      One or more fixed API keys, separated by commas, that apps can use. Keys made in your account work too.
  - name: LOCALAI_ADMIN_EMAIL
    group: Sign-in
    default: ""
    description: >-
      An email address that becomes admin when it signs in with OpenID or GitHub.
  - name: LOCALAI_OIDC_ISSUER
    group: Sign in with OpenID
    default: ""
    description: >-
      Your OpenID provider's issuer address, like https://auth.example.com.
  - name: LOCALAI_OIDC_CLIENT_ID
    group: Sign in with OpenID
    default: ""
    description: >-
      The client id from your provider.
  - name: LOCALAI_OIDC_CLIENT_SECRET
    group: Sign in with OpenID
    default: ""
    description: >-
      The client secret from your provider.
  - name: LOCALAI_THREADS
    group: Models
    default: ""
    description: >-
      CPU threads a model may use. Empty uses all physical cores.
  - name: LOCALAI_CONTEXT_SIZE
    group: Models
    default: ""
    description: >-
      Default context size for models that don't set one, like 4096.
  - name: LOCALAI_MAX_ACTIVE_BACKENDS
    group: Models
    default: "0"
    description: >-
      Most models kept loaded at once. Set to 1 on a small server so only one model uses memory. 0 means no limit.
  - name: LOCALAI_WATCHDOG_IDLE
    group: Models
    default: "false"
    description: >-
      Set to true to unload models that have been idle a while.
  - name: LOCALAI_WATCHDOG_IDLE_TIMEOUT
    group: Models
    default: "15m"
    description: >-
      How long a model may stay idle before it is unloaded.
  - name: LOCALAI_PRELOAD_MODELS
    group: Models
    default: ""
    description: >-
      Models to install on start, as a JSON list from the gallery.
  - name: LOCALAI_DISABLE_WEBUI
    group: Features
    default: "false"
    description: >-
      Set to true to serve only the API, with no web page.
  - name: LOCALAI_DISABLE_GALLERY_ENDPOINT
    group: Features
    default: "false"
    description: >-
      Set to true so models can't be installed from the gallery.
  - name: LOCALAI_DISABLE_MCP
    group: Features
    default: "false"
    description: >-
      Set to true to turn off MCP tools.
  - name: LOCALAI_CORS
    group: Server
    default: "false"
    description: >-
      Set to true to let web pages on other addresses call the API.
  - name: LOCALAI_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      error, warn, info, debug or trace.
---

# LocalAI

LocalAI runs language, image, speech and embedding models on your own hardware and serves them through the same API as OpenAI, so apps made for OpenAI can use your server instead. It works on a normal CPU, no graphics card needed.

## Features

- OpenAI-compatible API for chat, images, speech, transcription and embeddings
- Model gallery: install models with one click from the web page
- Chat, image and voice pages in the browser
- Agents, MCP tools and document collections
- Accounts with an admin, approvals and API keys
- Runs on CPU; GPU builds exist upstream

## How to use

1. Open LocalAI and create your account; the first one is the admin.
2. Open Models, pick a small model (like a 1B to 4B one) and install it.
3. Chat with it in the browser, or point an app at `http://[ZIMAOS-IP-ADDRESS]:7279/v1` with an API key from your account.

## Before you install

Sign-in is on (`LOCALAI_AUTH=true`): open `http://[ZIMAOS-IP-ADDRESS]:7279` and create your account, which becomes the admin. People who sign up after you wait for your approval (`LOCALAI_REGISTRATION_MODE=approval`). This is the CPU image; models are downloaded from the Models page into `/DATA/AppData/localai/models` and can take many GB of disk and memory, so start with a small one. The app is limited to 8 GB of memory; raise it in the app settings for bigger models. Thread count, model unloading, OpenID sign-in and more are in the Variables tab. The app is ready about 30 seconds after it starts.
