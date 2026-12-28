---
site: https://github.com/oobabooga/textgen
source: https://github.com/oobabooga/textgen
screenshots: [Chat with tools and web search]
keywords: [local AI, LLM, chatbot, llama.cpp, GGUF, text generation, OpenAI API, ChatGPT]
variables:
  - name: TEXTGEN_API_KEY
    group: API
    default: ""
    description: >-
      Key for the API on the second port. Blank uses the one made on the first
      start.
  - name: TEXTGEN_EXTRA_FLAGS
    group: Advanced
    default: ""
    description: >-
      More server.py flags, separated by spaces, for example --model my-model.gguf
      to load a model at start.
---

# TextGen

TextGen (text-generation-webui) is a web interface for running large language models on your own computer. Download GGUF models from Hugging Face in the app, then chat with them, write with them in notebook mode, or use them from other apps through its OpenAI-compatible API. This IceStore build runs on the CPU with llama.cpp, so it works on any x86 ZimaOS machine without a graphics card.

## Features

- Chat, instruct and notebook modes
- Download GGUF models from Hugging Face in the app
- Characters, presets and saved chats
- OpenAI-compatible API with a key
- Runs on the CPU with llama.cpp
- Extensions for more features

## How to use

1. Open TextGen and sign in with admin and the password from the log.
2. On the Model tab, paste a GGUF model name from Hugging Face and download it, then load it.
3. Chat on the Chat tab, or use the API with the key from the log.

## Before you install

Sign in with the user admin. The password is made on the first start, shown in the app's log and saved in /DATA/AppData/textgen/data/secrets.env as TEXTGEN_PASSWORD. Models run on the CPU. Pick a small GGUF model (1 to 8 billion parameters, Q4) so answers come at a usable speed.
