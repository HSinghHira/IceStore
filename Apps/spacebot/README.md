---
site: https://spacebot.sh
source: https://github.com/spacedriveapp/spacebot
screenshots: [Dashboard with inbox, token usage and activity]
keywords: [AI agents, chatbot, Discord bot, Slack bot, Telegram bot, LLM, memory, OpenClaw]
variables:
  - name: ANTHROPIC_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your Anthropic API key.
  - name: OPENAI_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your OpenAI API key.
  - name: OPENROUTER_API_KEY
    group: AI providers
    default: ""
    description: >-
      Your OpenRouter API key.
  - name: SPACEBOT_CHANNEL_MODEL
    group: AI providers
    default: ""
    description: >-
      Model used for chat, for example
      anthropic/claude-sonnet-4-20250514.
  - name: SPACEBOT_WORKER_MODEL
    group: AI providers
    default: ""
    description: >-
      Model used by workers for longer jobs.
  - name: DISCORD_BOT_TOKEN
    group: Chat apps
    default: ""
    description: >-
      Token of your Discord bot.
  - name: SLACK_BOT_TOKEN
    group: Chat apps
    default: ""
    description: >-
      Slack bot token.
  - name: SLACK_APP_TOKEN
    group: Chat apps
    default: ""
    description: >-
      Slack app token.
  - name: TELEGRAM_BOT_TOKEN
    group: Chat apps
    default: ""
    description: >-
      Token of your Telegram bot.
  - name: BRAVE_SEARCH_API_KEY
    group: Tools
    default: ""
    description: >-
      Brave Search API key for web search.
  - name: SPACEBOT_USER_TIMEZONE
    group: Server
    default: ""
    description: >-
      Time zone agents use, for example Europe/Berlin.
---

# Spacebot

Spacebot runs a team of AI agents that live in your chat apps. Each agent has its own personality, memory and skills, talks in Discord, Slack, Telegram or the web chat, and hands longer jobs to workers that run commands, browse the web and write code. A dashboard shows tasks, a wiki, token costs and everything the agents did.

## Features

- Agents with their own identity, long-term memory and skills
- Chat in Discord, Slack, Telegram, Twitch, webhooks or the built-in web chat
- Workers that run tools, a browser and code in a sandbox
- Tasks, a wiki and scheduled jobs for each agent
- Dashboard with activity and token cost per model
- Works with Anthropic, OpenAI, OpenRouter and other providers

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8580 in your browser.
2. Add an API key for Anthropic, OpenAI or OpenRouter in the settings, or as a variable in the app settings.
3. Chat with the default main agent in the web chat.
4. Add a Discord, Slack or Telegram bot token to bring the agent into your chats.

## Before you install

Spacebot's web page has no password. Keep the port on your home network or behind a VPN. The memory model (about 100 MB) downloads the first time it is needed. More settings are in the Variables tab; add them in the app settings.
