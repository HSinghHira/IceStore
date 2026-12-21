---
source: https://github.com/open-webui/open-terminal
keywords: [ai, sandbox, terminal, agents, code execution, open webui]
screenshots: [Analysing a CSV in Open WebUI, Serving a web page it built, Reading documents]
services:
  - { name: API docs, path: /docs, icon: code }
variables:
  - name: OPEN_TERMINAL_API_KEY
    group: Sign-in
    default: ""
    description: >-
      The API key clients must send. Not set means a new random key
      on every start, shown in the logs.
  - name: OPEN_TERMINAL_PACKAGES
    group: Setup
    default: ""
    description: >-
      apt packages to install on every start, like ffmpeg
      imagemagick.
  - name: OPEN_TERMINAL_PIP_PACKAGES
    group: Setup
    default: ""
    description: >-
      Python packages to install on every start.
  - name: OPEN_TERMINAL_ENABLE_AGENTS
    group: Agents
    default: "true"
    description: >-
      Set false to turn off the coding agents.
  - name: OPEN_TERMINAL_AGENTS
    group: Agents
    default: ""
    description: >-
      Only allow these agents, like claude-code,codex.
  - name: OPEN_TERMINAL_CORS_ALLOWED_ORIGINS
    group: Advanced
    default: "*"
    description: >-
      Websites allowed to call the API from a browser.
---

# Open Terminal

Open Terminal gives AI agents a computer of their own: a Linux container where they can run commands, edit files, install packages and run code, through a small API. Connect it to Open WebUI and your chats can run code and work with files for real, safely away from the rest of your server.

## Features

- Run shell commands and code in a sandboxed Linux container
- Read, write and upload files in its home folder
- Works with Open WebUI as a tool server, and over MCP
- Coding agents such as Codex, Claude Code and Gemini CLI can run inside
- Protected with an API key

## How to use

1. Open the app's logs and copy the API key, or set OPEN_TERMINAL_API_KEY yourself.
2. In Open WebUI, go to Settings, Tools and add http://[ZIMAOS-IP-ADDRESS]:7068 with that key.
3. Ask your AI to run some code.

## Before you install

Set OPEN_TERMINAL_API_KEY in the app settings so the key stays the same. Without it, a new key is printed in the app's logs on every start and Open WebUI has to be updated each time.

The AI gets full control of this container and passwordless sudo inside it, but not of ZimaOS itself. Don't mount other ZimaOS folders into it unless you want the AI to change them.
