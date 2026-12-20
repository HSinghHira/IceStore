---
source: https://github.com/worph/telegram-mcp
keywords: [mcp, telegram, ai, chat, bot]
services:
  - { name: Web page, path: /, icon: monitor }
  - { name: MCP endpoint, path: /mcp, icon: plug }
---

# Telegram MCP

Telegram MCP connects a Telegram bot to AI assistants over MCP. Messages you send the bot go to an AI on your server, and the AI answers you on Telegram with its send_message tool. AI apps can also message you on their own, for reminders and alerts.

## Features

- Two-way chat between Telegram and an MCP AI server
- send_message and send_photo tools for AI apps
- A web page for your bot token and the AI server address
- Works with Beacon, which finds it by itself

## How to use

1. Make a bot with BotFather in Telegram and copy its token.
2. Open Telegram MCP, paste the token and the address of your AI's MCP server, then save.
3. Send your bot a message on Telegram.

## Before you install

You need a Telegram bot token from BotFather, and an AI that talks MCP to answer the messages.

Telegram MCP has no password. Keep port 7042 on your home network. Settings are saved in /DATA/AppData/telegram-mcp/data.
