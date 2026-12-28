---
site: https://github.com/linuxserver/pelorus
source: https://github.com/linuxserver/docker-pelorus
keywords: [pelorus, ai agent, computer use, llm, ollama, desktop automation, ai]
variables:
  - name: CUSTOM_USER
    group: Login
    default: "zima"
    description: >-
      The username for the web desktop.
  - name: PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start, shown
      in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
  - name: SELKIES_PELORUS_PROVIDER
    group: AI model
    default: "anthropic"
    description: >-
      The model provider: anthropic, openai, gemini, openrouter, groq,
      mistral, deepseek, xai, together, fireworks, cerebras, ollama,
      lmstudio, llamacpp or custom. You can also pick it in the Pelorus pane.
  - name: SELKIES_PELORUS_ENDPOINT
    group: AI model
    default: ""
    description: >-
      The model API address, like http://[ZIMAOS-IP-ADDRESS]:11434/v1 for
      Ollama. Blank uses the provider's own.
  - name: SELKIES_PELORUS_MODEL
    group: AI model
    default: ""
    description: >-
      The model name. Needed for every provider except anthropic.
  - name: SELKIES_PELORUS_API_KEY
    group: AI model
    default: ""
    description: >-
      The API key for the provider.
  - name: SELKIES_PELORUS
    group: AI model
    default: ""
    description: >-
      Set to locked to fix the model to the settings above, so nobody can
      change it from the browser.
---

# Pelorus

Pelorus gives an AI model control of a Linux desktop: it sees the screen and moves the mouse and keyboard to do what you ask, like opening apps or filling in forms. You chat with it on the left and watch the desktop on the right. It works with Anthropic, OpenAI, Gemini, OpenRouter, Ollama, LM Studio and other model providers.

## Features

- Chat on one side, the live desktop on the other
- Works with cloud models or local ones from Ollama or LM Studio
- An API for running tasks from scripts
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8512 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Pick a model provider in the Pelorus pane on the left, add your API key, and ask it to do something on the desktop.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8512` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
