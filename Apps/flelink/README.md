---
screenshots: [Chat, Engine]
site: https://flelink.run
keywords: [ai, llm, local ai, chat, openai api, models, Ollama, ChatGPT]
services:
  - { name: Studio, path: /, icon: monitor }
  - { name: OpenAI API, path: /v1, icon: plug }
variables:
  - name: HF_TOKEN
    group: Models
    default: ""
    description: >-
      Your Hugging Face access token, for models you must accept terms for
      or private ones. Leave it out for public models.
  - name: FLE_CONTEXT
    group: Engine
    default: "0"
    description: >-
      How many tokens of conversation the model keeps, like 8192. 0 lets
      the recipe or FLE Link pick one that fits your memory.
  - name: FLE_THREADS
    group: Engine
    default: "0"
    description: >-
      How many CPU threads the engine uses. 0 picks them for you.
  - name: FLE_NO_UPDATE
    group: Updates
    default: ""
    description: >-
      Set to 1 to stop FLE Link checking for new engine and app versions.
      App updates come with a new IceStore version anyway.
---

# FLE Link

FLE Link checks what your machine can do, picks an open AI model that fits, downloads it and serves it. Chat with it in the browser Studio, or point your own tools and coding agents at its OpenAI and Anthropic compatible API.

In this app the model runs on the CPU: graphics cards are not passed in. Small models (1B to 8B) work well; big ones need a GPU machine.

## Features

- Shows which models fit your memory before it downloads anything
- Browser Studio: chat, model search on Hugging Face, downloads, engine log
- OpenAI (Chat Completions and Responses) and Anthropic (Messages) API on the same address
- Measured start settings (recipes) for each model, as plain llama-server commands
- Access key sign-in for other devices on your network

## How to use

1. Open the app logs and copy the access key under "Access key for other machines".
2. Open `http://[ZIMAOS-IP-ADDRESS]:7150` and sign in with the key.
3. Go to Models, pick a small model that shows as fitting, and download it.
4. Load it and chat in the Studio, or use `http://[ZIMAOS-IP-ADDRESS]:7150/v1` with the access key as the API key in your own apps.

## Before you install

Nothing needs to be set first. The access key is printed in the app's logs on the first start only; it is also kept as `access_key` in `settings.json` in `/DATA/AppData/flelink/data`. Models are large downloads (1 GB up to many GB) and are stored in the same folder. The image is amd64 only, and your graphics card is not passed in, so models run on the CPU: choose small ones. More settings (Hugging Face token, context size, threads) are in the Variables tab; add them in the app settings. It is ready in a few seconds.
