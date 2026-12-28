---
site: https://openhands.dev/
source: https://github.com/OpenHands/OpenHands
screenshots: [Automations]
keywords: [AI, coding agent, software engineer, claude code, codex, devin, automation, LLM]
variables:
  - name: OH_ENABLE_VSCODE
    group: Tools
    default: "true"
    description: >-
      Turns the built-in VS Code editor on or off.
---

# OpenHands Agent Canvas

OpenHands Agent Canvas runs AI coding agents on your own server and gives you one place to start conversations with them, watch them work in a terminal, browser and editor, and set up automations that run on a schedule or on events from GitHub, Slack or Linear. It runs the open-source OpenHands agent out of the box and can also drive Claude Code, Codex, Gemini CLI and other ACP agents with your own API keys.

## Features

- Chat with coding agents that edit, run and test code
- Built-in VS Code, terminal and browser for each conversation
- Works with OpenHands, Claude Code, Codex, Gemini CLI and more
- Automations on a schedule or on GitHub, Slack and Linear events
- Bring your own model provider and API keys
- Projects folder shared with the Files app

## How to use

1. Open the app and add your model provider and API key in the settings.
2. Put a project in /DATA/AppData/openhands/projects with the Files app (or clone one in a conversation).
3. Start a conversation and tell the agent what to build or fix.
4. Create automations for recurring tasks.

## Before you install

Anyone who can open this app on your network can run code through the agents, so only use it on a home network you trust. The agents need an API key from a model provider (OpenAI, Anthropic, OpenRouter and others), added in the app settings.
