---
site: https://github.com/stackblitz-labs/bolt.diy
source: https://github.com/stackblitz-labs/bolt.diy
screenshots: [Home, Chat, Settings]
keywords: [ai coding, app builder, llm, code generation, ollama, Bolt.new, Lovable, v0]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: OPENAI_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your OpenAI API key.
  - name: ANTHROPIC_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your Anthropic API key.
  - name: GOOGLE_GENERATIVE_AI_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your Google Gemini API key.
  - name: OPEN_ROUTER_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your OpenRouter API key.
  - name: GROQ_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your Groq API key.
  - name: XAI_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your xAI (Grok) API key.
  - name: HuggingFace_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your Hugging Face API key.
  - name: TOGETHER_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your Together AI API key.
  - name: OLLAMA_API_BASE_URL
    group: Local models
    default: ""
    description: >-
      Address of your Ollama server, like http://192.168.1.20:11434.
  - name: LMSTUDIO_API_BASE_URL
    group: Local models
    default: ""
    description: >-
      Address of your LM Studio server, like http://192.168.1.20:1234.
  - name: DEFAULT_NUM_CTX
    group: Local models
    default: ""
    description: >-
      Context size for Ollama models, like 32768. Smaller uses less
      memory.
  - name: VITE_LOG_LEVEL
    group: Logs
    default: "debug"
    description: >-
      debug, info, warn or error.
---

# bolt.diy

bolt.diy is the open source version of Bolt.new. Type what you want to build and an AI model writes, runs and previews a full-stack web app in your browser. Use OpenAI, Anthropic, Google, Groq, OpenRouter, a local Ollama or many other providers.

## Features

- Builds and runs Node.js apps right in the browser
- Works with 19 AI providers, including local Ollama and LM Studio
- Live preview, code editor and terminal
- Download the project as a zip or push it to GitHub
- Attach images to your prompts

## How to use

1. Open bolt.diy from the your dashboard.
2. Pick a provider and model, then paste its API key in the key box.
3. Describe the app you want and watch it being built.

## Before you install

bolt.diy needs an AI provider. Paste an API key in the chat box after the install, or add it in the app settings so it is ready for everyone (the Variables tab lists them). A local Ollama works too: set `OLLAMA_API_BASE_URL` to its address, like `http://192.168.1.20:11434`. The in-browser preview works best in Chrome or Edge.
