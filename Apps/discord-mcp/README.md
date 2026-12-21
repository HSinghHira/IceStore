---
source: https://github.com/BookJJun-IJ/DiscordMCP
keywords: [mcp, discord, ai, bot, chat]
services:
  - { name: Setup page, path: /, icon: monitor }
  - { name: MCP endpoint, path: /mcp, icon: plug }
---

# Discord MCP

Discord MCP is an MCP server for Discord. AI apps connect to it and can send messages and rich embeds to your Discord channels and list the channels of your server. A small web page takes your bot token and default channel.

## Features

- send_message and send_embed tools for AI apps
- List the text channels of your Discord server
- A web page for the bot token and default channel
- Works with Beacon, which finds it by itself

## How to use

1. Make a bot in the Discord Developer Portal and invite it to your server.
2. Open Discord MCP and paste the bot token and a channel.
3. In your AI app, add the MCP server http://[ZIMAOS-IP-ADDRESS]:7066/mcp

## Before you install

Discord MCP has no password. Keep port 7066 on your home network.

You need a Discord bot token. Make the bot in the Discord Developer Portal and give it permission to send messages in your channel.
