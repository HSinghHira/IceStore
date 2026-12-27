---
site: https://lmstudio.ai/
source: https://github.com/linuxserver/docker-lm-studio
keywords: [lm studio, llm, local ai, chatbot, gguf, ollama, ChatGPT]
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
---

# LM Studio

LM Studio is a desktop app for finding, downloading and chatting with large language models on your own hardware, with an OpenAI-compatible local server. This app runs the desktop version of LM Studio on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Search and download models
- Chat with models offline
- OpenAI-compatible local API
- Runs on the CPU without a GPU
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7896 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Download a small model and start a chat. Larger models need more memory.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7896` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
