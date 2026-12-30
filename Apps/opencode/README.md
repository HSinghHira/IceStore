---
site: https://opencode.ai
source: https://github.com/anomalyco/opencode
screenshots: [Desktop]
keywords: [AI coding agent, coding assistant, Cursor, Copilot, LLM, developer, Ollama]
variables:
  - name: OPENCODE_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Your own server password. Empty makes a new one on every
      start and shows it in the log.
  - name: ANTHROPIC_API_KEY
    group: Providers
    default: ""
    description: >-
      An Anthropic API key.
  - name: OPENAI_API_KEY
    group: Providers
    default: ""
    description: >-
      An OpenAI API key.
  - name: OPENCODE_LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      How much the log shows.
---

# OpenCode

OpenCode is an open source coding agent. Describe what you want to build, change or fix, and it writes and edits the files for you, runs tests and explains code you did not write. Pick the AI you want: Anthropic, OpenAI, Google, OpenRouter or a model at home with Ollama. Your sessions stay on your server, so you can start on one device and carry on from another.

## Features

- Writes, edits and explains code in your projects
- Shows every change with the lines added and removed
- Works with many AI providers and local models
- Browse files and open a terminal next to the chat
- Several sessions at once, each in its own tab
- Sessions saved on your server

## How to use

1. Open the app's log in ZimaOS and copy the server password it shows.
2. Open http://[ZIMAOS-IP-ADDRESS]:8636 in your browser and sign in with that password.
3. Connect an AI provider in the settings and open a folder in /workspace.

## Before you install

A new password is made on every start unless you set your own. Add OPENCODE_PASSWORD in the app settings to keep one password. Put your projects in the workspace folder. OpenCode can read and change every file there. If you pick a cloud model, your messages and the code it works on are sent to that provider. More settings are in the Variables tab; add them in the app settings.
